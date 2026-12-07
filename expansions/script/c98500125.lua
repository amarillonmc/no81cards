--干支神 亥骑
function c98500125.initial_effect(c)
	--be target
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(98500125,0))
	e1:SetCategory(CATEGORY_CONTROL)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,98500125)
	e1:SetCondition(c98500125.condition)
	e1:SetCost(c98500125.cost)
	e1:SetTarget(c98500125.target)
	e1:SetOperation(c98500125.operation)
	c:RegisterEffect(e1)
	--summon from hand
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(98500125,1))
	e2:SetCategory(CATEGORY_SUMMON+CATEGORY_POSITION)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,98500126)
	e2:SetTarget(c98500125.hsptg)
	e2:SetOperation(c98500125.hspop)
	c:RegisterEffect(e2)
	--flip
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(98500125,2))
	e3:SetCategory(CATEGORY_POSITION+CATEGORY_CONTROL)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,98500126)
	e3:SetTarget(c98500125.destg)
	e3:SetOperation(c98500125.desop)
	c:RegisterEffect(e3)
end
function c98500125.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsFacedown() and not re:IsActiveType(TYPE_MONSTER)
end
function c98500125.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local op=Duel.SelectOption(tp,aux.Stringid(98500125,7),aux.Stringid(98500125,8))
	if op==0 then
		Duel.ChangePosition(e:GetHandler(),POS_FACEUP_ATTACK)
	else
		Duel.ChangePosition(e:GetHandler(),POS_FACEUP_DEFENSE)
	end
end
function c98500125.filter(c)
	return c:IsControlerCanBeChanged() and c:IsType(TYPE_MONSTER)
end
function c98500125.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c98500125.filter,tp,0,LOCATION_MZONE,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,nil,1,0,0)
end
function c98500125.operation(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.IsExistingMatchingCard(c98500125.filter,tp,0,LOCATION_MZONE,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)
	local g=Duel.SelectMatchingCard(tp,c98500125.filter,tp,0,LOCATION_MZONE,1,1,nil)
	local tc=g:GetFirst()
	if not tc or Duel.GetControl(tc,tp,PHASE_END,1)==0 then return end
	if Duel.IsExistingMatchingCard(c98500125.filter3,tp,LOCATION_MZONE,0,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(98500125,3)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
		local sg=Duel.SelectMatchingCard(tp,c98500125.filter3,tp,LOCATION_MZONE,0,1,1,nil)
		local sc=sg:GetFirst()
		if sc then
			Duel.HintSelection(sg)
			Duel.ChangePosition(sc,POS_FACEDOWN_DEFENSE)
		end
	end
end
function c98500125.filter3(c)
	return c:IsFaceup() and c:IsCanTurnSet()
end
function c98500125.hsptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c98500125.filter3(chkc) end
	if chk==0 then return (e:GetHandler():IsSummonable(true,nil) or e:GetHandler():IsMSetable(true,nil)) and (Duel.IsExistingTarget(c98500125.filter3,tp,LOCATION_MZONE,0,1,nil) or (Duel.IsPlayerAffectedByEffect(tp,98500000) and Duel.IsExistingTarget(c98500125.filter3,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil))) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local g
	if Duel.IsPlayerAffectedByEffect(tp,98500000) then
		g=Duel.SelectTarget(tp,c98500125.filter3,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	else
		g=Duel.SelectTarget(tp,c98500125.filter3,tp,LOCATION_MZONE,0,1,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,0,0)
end
function c98500125.filter4(c)
	return c:IsFacedown()
end
function c98500125.hspop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e0:SetCode(EVENT_SUMMON_SUCCESS)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_OATH)
	e0:SetCountLimit(1,98500520)
	e0:SetReset(RESET_EVENT+0x7e0000)
	e0:SetOperation(c98500125.efilter)
	c:RegisterEffect(e0)
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_MSET)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_OATH)
	e4:SetCountLimit(1,98500520)
	e4:SetReset(RESET_PHASE+PHASE_END)
	e4:SetOperation(c98500125.efilter)
	Duel.RegisterEffect(e4,tp)
	Duel.BreakEffect()
	local ts={}
	if c:IsSummonable(true,nil) then
		ts[#ts+1]=aux.Stringid(98500125,9)
	end
	if c:IsMSetable(true,nil) then
		ts[#ts+1]=aux.Stringid(98500125,10)
	end
	if #ts==0 then return end
	local opt=Duel.SelectOption(tp,table.unpack(ts))
	if ts[opt+1]==aux.Stringid(98500125,9) then
		Duel.Summon(tp,c,true,nil)
	else
		Duel.MSet(tp,c,true,nil)
	end
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)
	end
end
function c98500125.efilter(e,tp,eg,ep,ev,re,r,rp)
	local g2=Duel.GetMatchingGroup(c98500125.filter4,tp,LOCATION_MZONE,0,nil)
	Duel.ShuffleSetCard(g2)
end
function c98500125.filter5(c)
	return c:IsFaceup() and c:IsCanTurnSet()
end
function c98500125.filter6(c)
	return c:IsControlerCanBeChanged() and c:IsFacedown() and c:IsType(TYPE_MONSTER)
end
function c98500125.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c98500125.filter5,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_POSITION,nil,1,0,0)
end
function c98500125.desop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local g=Duel.SelectMatchingCard(tp,c98500125.filter5,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	local tc=g:GetFirst()
	if not tc or not tc:IsLocation(LOCATION_MZONE) or not tc:IsFaceup() then return end
	Duel.HintSelection(g)
	if Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)==0 then return end
	if Duel.IsExistingMatchingCard(c98500125.filter4,tp,0,LOCATION_ONFIELD,1,nil)
		and Duel.IsExistingMatchingCard(c98500125.filter6,tp,0,LOCATION_MZONE,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(98500125,4)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)
		local g2=Duel.SelectMatchingCard(tp,c98500125.filter6,tp,0,LOCATION_MZONE,1,1,nil)
		local tc2=g2:GetFirst()
		if tc2 then
			Duel.HintSelection(g2)
			Duel.GetControl(tc2,tp,PHASE_MAIN1,2)
		end
	end
end
