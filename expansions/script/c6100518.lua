--终于混沌的拮抗
local s,id,o=GetID()

function s.initial_effect(c)
	--手卡盖放阶段1：当场上有卡的效果发动时，记录该连锁号
	local e0a=Effect.CreateEffect(c)
	e0a:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e0a:SetCode(EVENT_CHAINING)
	e0a:SetRange(LOCATION_HAND)
	e0a:SetCondition(s.reccon)
	e0a:SetOperation(s.recop)
	c:RegisterEffect(e0a)

	--手卡盖放阶段2：对应场上的效果处理后，不入连锁询问是否从手卡盖放
	local e0b=Effect.CreateEffect(c)
	e0b:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e0b:SetCode(EVENT_CHAIN_SOLVED)
	e0b:SetRange(LOCATION_HAND)
	e0b:SetCondition(s.setcon)
	e0b:SetOperation(s.setop)
	c:RegisterEffect(e0b)

		local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e0:SetCondition(s.actcon)
	c:RegisterEffect(e0)

	--①：怪兽召唤成功
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,2))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)

	--①：从额外卡组特殊召唤成功
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(s.spcon)
	c:RegisterEffect(e2)

	--②：被效果送去墓地的场合，若自己场上没有怪兽或只有暗属性怪兽，这张卡加入手卡
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCountLimit(1,id+1)
	e3:SetCondition(s.gycon)
	e3:SetTarget(s.gytg)
	e3:SetOperation(s.gyop)
	c:RegisterEffect(e3)
end

-- === 手卡监控：不入连锁盖放与当回合发动权限 ===
function s.reccon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认是在场上发动的卡的效果
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return loc and (loc&LOCATION_ONFIELD)~=0
end

function s.recop(e,tp,eg,ep,ev,re,r,rp)
	-- 绑定连锁编号 ev，在当前连锁结束时自动消除
	e:GetHandler():RegisterFlagEffect(id+2,RESET_EVENT+RESETS_STANDARD+RESET_CHAIN,0,1,ev)
end

function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or not c:IsSSetable() then return false end
	if c:GetFlagEffect(id+2)==0 then return false end
	-- 核对刚处理完毕的连锁 link (ev) 是否正是此前记录的场上效果
	local labels={c:GetFlagEffectLabel(id+2)}
	for _,lbl in ipairs(labels) do
		if lbl==ev then return true end
	end
	return false
end

function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or not c:IsSSetable() then return end
	if Duel.SelectYesNo(tp,94) then -- 是否现在使用这张卡的效果？
		-- 非公开情况下给对方观看
		if not c:IsPublic() then
			Duel.ConfirmCards(1-tp,c)
		end
		if Duel.SSet(tp,c)>0 then
		end
	end
end

function s.actcon(e)
	return Duel.IsExistingMatchingCard(Card.IsDiscardable,e:GetHandlerPlayer(),LOCATION_HAND,0,1,nil)
end

-- === 效果①：触发、搜索/盖放、回手 ===
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsSummonLocation,1,nil,LOCATION_EXTRA)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 若是在由自身效果盖放的回合发动，必须支付丢弃1张手卡的Cost
	local need_discard = c:IsStatus(STATUS_SET_TURN) 
	if chk==0 then
		if need_discard then
			return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil)
		end
		return true
	end
	if need_discard then
		Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
	end
end

function s.thfilter(c)
	-- 1只「破碎世界的魔术师」
	if c:IsCode(6100148) and c:IsType(TYPE_MONSTER) then
		return c:IsAbleToHand()
	end
	-- 或者1张其他的「破碎世界」陷阱卡
	if c:IsSetCard(0x616) and c:IsType(TYPE_TRAP) and not c:IsCode(id) then
		return c:IsAbleToHand() or c:IsSSetable()
	end
	return false
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,0,tp,LOCATION_DECK+LOCATION_GRAVE)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		if tc:IsType(TYPE_MONSTER) then
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,tc)
		else
			local b1=tc:IsAbleToHand()
			local b2=tc:IsSSetable()
			local op=0
			if b1 and b2 then
				op=Duel.SelectOption(tp,1190,1153) -- "加入手卡" / "盖放"
			elseif b1 then
				op=0
			else
				op=1
			end
			
			if op==0 then
				Duel.SendtoHand(tc,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,tc)
			else
				Duel.SSet(tp,tc)
			end
		end
	end
end

-- === 效果②：被效果送去墓地的场合回收 ===
function s.gyfilter(c)
	return not c:IsAttribute(ATTRIBUTE_DARK)
end

function s.gycon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsReason(REASON_EFFECT) then return false end
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,0,nil)
	return #g==0 or not g:IsExists(s.gyfilter,1,nil)
end

function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end

function s.gyop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SendtoHand(c,nil,REASON_EFFECT)>0 then
		Duel.ConfirmCards(1-tp,c)
	end
end