--魔戒仪士对阵终路-牙狼
function c82599997.initial_effect(c)
	--link summon
	c:EnableReviveLimit()
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkSetCard,0x821),1,1)
	--atk
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,82599997)
	e1:SetCondition(c82599997.atkcon)
	e1:SetTarget(c82599997.atktg)
	e1:SetOperation(c82599997.atkop)
	c:RegisterEffect(e1)
	--token
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN+CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,82599897)
	e2:SetTarget(c82599997.tktg)
	e2:SetOperation(c82599997.tkop)
	c:RegisterEffect(e2)
	--atk
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,82599797)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCost(c82599997.atkcost)
	e3:SetTarget(c82599997.atktg)
	e3:SetOperation(c82599997.atkop)
	c:RegisterEffect(e3)
end
function c82599997.atkfilter(c)
	return c:IsSetCard(0x821) and c:IsType(TYPE_MONSTER)
end
function c82599997.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
function c82599997.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	local atk=Duel.GetMatchingGroupCount(c82599997.atkfilter,tp,LOCATION_GRAVE,0,nil)*1000
	if chk==0 then return not e:GetHandler():GetBaseAttack()~=atk end
end
function c82599997.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local atk=Duel.GetMatchingGroupCount(c82599997.atkfilter,tp,LOCATION_GRAVE,0,nil)*1000
	if c:IsRelateToChain() and c:IsFaceup() then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_BASE_ATTACK_FINAL)
		e1:SetValue(atk)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
function c82599997.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local zone=e:GetHandler():GetLinkedZone(tp)
		local ct=Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)
		return ct~=0 and Duel.IsPlayerCanSpecialSummonMonster(tp,82599981,0xa821,TYPES_TOKEN_MONSTER,2500,2000,9,RACE_WARRIOR,ATTRIBUTE_LIGHT,POS_FACEUP,tp,0,zone) and e:GetHandler():GetBaseAttack()~=0
	end
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
function c82599997.tkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local zone=e:GetHandler():GetLinkedZone(tp)
	if zone==0 then return end
	if Duel.IsPlayerCanSpecialSummonMonster(tp,82599981,0xa821,TYPES_TOKEN_MONSTER,2500,2000,9,RACE_WARRIOR,ATTRIBUTE_LIGHT,POS_FACEUP,tp,0,zone) then
		local token=Duel.CreateToken(tp,82599981)
		if Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP,zone)>0 and c:IsRelateToChain() and c:IsFaceup() then
			Duel.BreakEffect()
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_SET_BASE_ATTACK_FINAL)
			e1:SetValue(0)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
			c:RegisterEffect(e1)
		end
	end
end
function c82599997.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsSetCard,1,nil,0xa821) end
	local g=Duel.SelectReleaseGroup(tp,Card.IsSetCard,1,1,nil,0xa821)
	Duel.Release(g,REASON_COST)
end
