--昭示终局的风暴
local s,id,o=GetID()
function s.initial_effect(c)
	--也能把自己墓地1只暗属性怪兽除外，在盖放的回合发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e0:SetCondition(s.setactcon)
	c:RegisterEffect(e0)

	--①：确认暗属性怪兽使对方怪兽变里侧守备 + 注册整局准备阶段效果
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end

-- === 盖放当回合发动代价 ===
function s.rmcostfilter(c)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end

function s.setactcon(e)
	return Duel.IsExistingMatchingCard(s.rmcostfilter,e:GetHandlerPlayer(),LOCATION_GRAVE,0,1,nil)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		if c:IsStatus(STATUS_SET_TURN) then
			return Duel.IsExistingMatchingCard(s.rmcostfilter,tp,LOCATION_GRAVE,0,1,nil)
		end
		return true
	end
	if c:IsStatus(STATUS_SET_TURN) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local g=Duel.SelectMatchingCard(tp,s.rmcostfilter,tp,LOCATION_GRAVE,0,1,1,nil)
		Duel.Remove(g,POS_FACEUP,REASON_COST)
	end
end

-- === 效果①：确认怪兽与变里侧守备 ===
function s.cfilter(c)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_MONSTER)
		and (c:IsLocation(LOCATION_HAND) or c:IsFaceup())
end

function s.posfilter(c)
	return c:IsCanTurnSet()
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(s.posfilter,tp,0,LOCATION_MZONE,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_POSITION,nil,1,1-tp,LOCATION_MZONE)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local opp_g=Duel.GetMatchingGroup(s.posfilter,tp,0,LOCATION_MZONE,nil)
	local max_ct=math.min(3,#opp_g)
	
	if max_ct>0 and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil) then
		local sg=Group.CreateGroup()
		-- 使用基础循环筛选最多 max_ct 只卡名不同的暗属性怪兽
		while #sg<max_ct do
			local cg=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,sg)
			local selectable=Group.CreateGroup()
			for tc in aux.Next(cg) do
				if not sg:IsExists(Card.IsCode,1,nil,tc:GetCode()) then
					selectable:AddCard(tc)
				end
			end
			if #selectable==0 then break end
			-- 已选至少1只后，询问是否继续选择
			if #sg>0 and not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then break end
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
			local tc=selectable:Select(tp,1,1,nil):GetFirst()
			if not tc then break end
			sg:AddCard(tc)
		end
		
		if #sg>0 then
			-- 区分手卡与场上进行确认提示
			local hg=sg:Filter(Card.IsLocation,nil,LOCATION_HAND)
			local fg=sg:Filter(Card.IsLocation,nil,LOCATION_MZONE)
			if #hg>0 then
				Duel.ConfirmCards(1-tp,hg)
				Duel.ShuffleHand(tp)
			end
			if #fg>0 then
				Duel.HintSelection(fg)
			end
			
			-- 选那个数量的对方场上怪兽变成里侧守备表示
			local ct=#sg
			local cur_opp_g=Duel.GetMatchingGroup(s.posfilter,tp,0,LOCATION_MZONE,nil)
			if #cur_opp_g>=ct then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
				local tg=cur_opp_g:Select(tp,ct,ct,nil)
				Duel.HintSelection(tg)
				Duel.ChangePosition(tg,POS_FACEDOWN_DEFENSE)
			end
		end
	end
	
	-- 自己没有把以下效果适用过的场合，再让以下效果适用（整局有效）
	if Duel.GetFlagEffect(tp,id+1)==0 then
		local c=e:GetHandler()
		Duel.RegisterFlagEffect(tp,id+1,0,0,1)
		
		-- 客户端UI光环提示
		local e_hint=Effect.CreateEffect(c)
		e_hint:SetType(EFFECT_TYPE_FIELD)
		e_hint:SetCode(0)
		e_hint:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
		e_hint:SetDescription(aux.Stringid(id,2)) -- "昭示终局的风暴：对方场上有怪兽时准备阶段可回收/盖放「破碎世界」魔陷"
		e_hint:SetTargetRange(1,0)
		Duel.RegisterEffect(e_hint,tp)
		
		-- 注册整局生效的双方准备阶段连续效果
		local e_sb=Effect.CreateEffect(c)
		e_sb:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e_sb:SetCode(EVENT_PHASE+PHASE_STANDBY)
		e_sb:SetCountLimit(1)
		e_sb:SetCondition(s.sbcon)
		e_sb:SetOperation(s.sbop)
		Duel.RegisterEffect(e_sb,tp)
	end
end

-- === 整局效果：双方准备阶段检索/盖放「破碎世界」魔陷 ===
function s.sbfilter(c)
	-- 除外区的里侧卡不可选取，必须表侧或位于墓地
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsSetCard(0x616) and c:IsType(TYPE_SPELL+TYPE_TRAP)
		and (c:IsAbleToHand() or c:IsSSetable())
end

function s.sbcon(e,tp,eg,ep,ev,re,r,rp)
	-- 只要对方场上有怪兽存在，且墓地·除外存在可操作的本家魔陷
	return Duel.GetFlagEffect(tp,id+1)>0
		and Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.sbfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
end

function s.sbop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(id,3)) then -- "是否选墓地·除外的1张「破碎世界」魔陷加入手卡或盖放？"
		Duel.Hint(HINT_CARD,0,id)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.sbfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
		local tc=g:GetFirst()
		if tc then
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