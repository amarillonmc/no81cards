--破碎世界的高塔
local s,id,o=GetID()
function s.initial_effect(c)
	--①：发动时的效果处理（可选检索 + 条件发动限制）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)

	--②：1回合1次，破坏抽1，下回合准备阶段墓地回收同属性怪兽
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
end

-- === 效果①：发动时可选检索 ===
function s.attrfilter(c,attr)
	return c:IsFaceup() and c:IsAttribute(attr)
end

function s.thfilter1(c,tp)
	-- 相同属性不在自己场上存在的「破碎世界」怪兽
	return c:IsSetCard(0x616) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
		and not Duel.IsExistingMatchingCard(s.attrfilter,tp,LOCATION_MZONE,0,1,nil,c:GetAttribute())
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 申报可能进行的卡组检索
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,0,tp,LOCATION_DECK)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(s.thfilter1,tp,LOCATION_DECK,0,nil,tp)
	if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local sg=g:Select(tp,1,1,nil)
		if #sg>0 and Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then
			Duel.ConfirmCards(1-tp,sg)
			-- 那个场合，这个回合自己不能把「破碎世界的高塔」发动
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
			e1:SetDescription(aux.Stringid(id,2))
			e1:SetCode(EFFECT_CANNOT_ACTIVATE)
			e1:SetTargetRange(1,0)
			e1:SetValue(s.aclimit)
			e1:SetReset(RESET_PHASE+PHASE_END)
			Duel.RegisterEffect(e1,tp)
		end
	end
end

function s.aclimit(e,re,tp)
	-- 仅限制同名卡的卡片发动，不影响已在场上适用的②效果
	return re:GetHandler():IsCode(id) and re:IsHasType(EFFECT_TYPE_ACTIVATE)
end

-- === 效果②：破坏抽卡与下回合准备阶段回收 ===
function s.desfilter(c)
	return c:IsSetCard(0x616) and c:IsType(TYPE_MONSTER) and c:IsDestructable()
		and (c:IsLocation(LOCATION_HAND) or c:IsFaceup())
end

function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.desfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil)
		and Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_HAND+LOCATION_MZONE)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

function s.thfilter2(c,attr)
	return c:IsType(TYPE_MONSTER) and c:IsAttribute(attr) and c:IsAbleToHand()
end

function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectMatchingCard(tp,s.desfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		-- 破坏前捕获其属性
		local attr=tc:GetAttribute()
		if Duel.Destroy(tc,REASON_EFFECT)>0 then
			Duel.Draw(tp,1,REASON_EFFECT)
			-- 只要怪兽被破坏成功，便注册下个回合准备阶段的墓地回收效果
			if attr~=0 then
				local next_turn=Duel.GetTurnCount()+1
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
				e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
				e1:SetCountLimit(1)
				e1:SetLabel(attr)
				e1:SetCondition(function(eff,tp_eff,eg_eff,ep_eff,ev_eff,re_eff,r_eff,rp_eff)
					local a=eff:GetLabel()
					-- 【核心修复】：用单参数闭包提前锁定属性 a，避免老版 NecroValleyFilter 丢失额外参数
					return Duel.GetTurnCount()==next_turn
						and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(function(mc) return s.thfilter2(mc,a) end),tp_eff,LOCATION_GRAVE,0,1,nil)
				end)
				e1:SetOperation(s.thop2)
				e1:SetReset(RESET_PHASE+PHASE_END,2)
				Duel.RegisterEffect(e1,tp)
			end
		end
	end
end

function s.thop2(e,tp,eg,ep,ev,re,r,rp)
	local attr=e:GetLabel()
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	-- 【核心修复】：同样改用单参数闭包
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(function(mc) return s.thfilter2(mc,attr) end),tp,LOCATION_GRAVE,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then
			Duel.ConfirmCards(1-tp,tc)
		end
	end
	e:Reset()
end