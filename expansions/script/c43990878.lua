--鸿园之兽的云起
function c43990878.initial_effect(c)
	aux.AddCodeList(c,43990877)
	--act in hand
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(43990878,2))
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_QP_ACT_IN_NTPHAND)
	e0:SetCondition(c43990878.handcon)
	c:RegisterEffect(e0)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,43990878+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c43990878.target)
	e1:SetOperation(c43990878.activate)
	c:RegisterEffect(e1)
	--remove
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(43990878,1))
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e2:SetCode(EVENT_MOVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_GRAVE+LOCATION_REMOVED)
	e2:SetCountLimit(1,43990878)
	e2:SetCondition(c43990878.rmcon)
	e2:SetCost(c43990878.rmcost)
	e2:SetTarget(c43990878.rmtg)
	e2:SetOperation(c43990878.rmop)
	c:RegisterEffect(e2)
	--counter
	Duel.AddCustomActivityCounter(43990878,ACTIVITY_SPSUMMON,c43990878.counterfilter)
end
function c43990878.counterfilter(c)
	return not c:IsCode(43990877)
end
function c43990878.handcon(e)
	return Duel.GetCustomActivityCount(43990878,e:GetHandlerPlayer(),ACTIVITY_SPSUMMON)~=0
end
function c43990878.spfilter(c,e,tp,chk)
	return c:IsSetCard(0x6510) and c:IsDefenseBelow(3000) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function c43990878.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c43990878.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,0) end--Duel.IsPlayerAffectedByEffect(tp,59822133)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function c43990878.activate(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sc=Duel.SelectMatchingCard(tp,c43990878.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,1):GetFirst()
	if sc then
		Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)
	end
end
function c43990878.cfilter(c)
	return c:IsSetCard(0x6510) and c:IsLocation(LOCATION_MZONE) and c:IsPreviousLocation(LOCATION_REMOVED) and not c:IsReason(REASON_SPSUMMON) and c:IsFaceup()
end
function c43990878.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c43990878.cfilter,1,nil)
end
function c43990878.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToDeckAsCost() end
	Duel.SendtoDeck(e:GetHandler(),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function c43990878.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(Card.IsSetCard,tp,LOCATION_GRAVE,0,e:GetHandler(),0x6510):Filter(Card.IsAbleToRemove,nil)
	if chk==0 then return #g>0 end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,#g,0,0)
end
function c43990878.rmop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(Card.IsSetCard,tp,LOCATION_GRAVE,0,nil,0x6510):Filter(Card.IsAbleToRemove,nil)
	Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
end
