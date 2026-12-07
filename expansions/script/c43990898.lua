--姬川祈
function c43990898.initial_effect(c)
	aux.AddCodeList(c,43990899)
	--set
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(43990898,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetCountLimit(1,43990898-1)
	e1:SetCondition(c43990898.icon)
	e1:SetCost(c43990898.setcost)
	e1:SetTarget(c43990898.settg)
	e1:SetOperation(c43990898.setop)
	c:RegisterEffect(e1)
	local e0=e1:Clone()
	e0:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e0:SetType(EFFECT_TYPE_QUICK_O)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCondition(c43990898.qcon)
	c:RegisterEffect(e0)
	--spsummon
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(43990898,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_GRAVE+LOCATION_REMOVED)
	e2:SetCountLimit(1,43990898)
	e2:SetCondition(c43990898.spcon)
	e2:SetTarget(c43990898.sptg)
	e2:SetOperation(c43990898.spop)
	c:RegisterEffect(e2)
end
function c43990898.cfilter(c)
	return c:IsCode(43990899) and c:IsFaceup()
end
function c43990898.icon(e,tp,eg,ep,ev,re,r,rp)
	return not Duel.IsExistingMatchingCard(c43990898.cfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
function c43990898.qcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(c43990898.cfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
function c43990898.setcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	Duel.Release(e:GetHandler(),REASON_COST)
end
function c43990898.pfilter(c,tp)
	return aux.IsCodeListed(c,43990899) and not c:IsForbidden() and c:CheckUniqueOnField(tp)
		and (c:IsType(TYPE_CONTINUOUS) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 or c:IsType(TYPE_FIELD))
end
function c43990898.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c43990898.pfilter,tp,LOCATION_DECK,0,1,nil,tp) end
end
function c43990898.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local tc=Duel.SelectMatchingCard(tp,c43990898.pfilter,tp,LOCATION_DECK,0,1,1,nil,tp):GetFirst()
	if tc then
		if tc:IsType(TYPE_CONTINUOUS) then
			Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
		else
			local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
			if fc then
				Duel.SendtoGrave(fc,REASON_RULE)
				Duel.BreakEffect()
			end
			Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
		end
	end
end
function c43990898.confilter(c,tp)
	return aux.IsCodeListed(c,43990899)-- and c:IsPreviousControler(tp)
		and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEUP)
		--and c:GetReasonPlayer()==1-tp and not c:IsReason(REASON_RULE)
end
function c43990898.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c43990898.confilter,1,nil,tp) and not eg:IsContains(e:GetHandler())
end
function c43990898.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetMZoneCount(tp)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function c43990898.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToChain() or Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(Card.IsAbleToDeck),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	if #g==0 or not Duel.SelectYesNo(tp,aux.Stringid(43990898,2)) then return end
	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=g:Select(tp,1,#g,nil)
	Duel.HintSelection(sg)
	Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
