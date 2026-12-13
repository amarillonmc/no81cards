--恶性复活
function c9910911.initial_effect(c)
	aux.AddCodeList(c,9910871,9910909)
	aux.AddRitualProcGreater2(c,c9910911.ritual_filter,LOCATION_GRAVE+LOCATION_EXTRA)
	--special summon
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,9910911)
	e2:SetCost(c9910911.spcost)
	e2:SetTarget(c9910911.sptg)
	e2:SetOperation(c9910911.spop)
	c:RegisterEffect(e2)
end
function c9910911.ritual_filter(c)
	return c:IsFaceupEx() and c:IsCode(9910909)
end
function c9910911.cfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
		and Duel.IsExistingMatchingCard(c9910911.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp,c:GetRace())
end
function c9910911.spfilter(c,e,tp,race)
	return aux.IsCodeListed(c,9910871) and c:IsLevel(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and not c:IsRace(race)
end
function c9910911.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost()
		and Duel.IsExistingMatchingCard(c9910911.cfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,c9910911.cfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	g:AddCard(e:GetHandler())
	Duel.Remove(g,POS_FACEUP,REASON_COST)
	e:SetLabel(g:GetFirst():GetRace())
end
function c9910911.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local race=e:GetLabel()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(c9910911.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp,race) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function c9910911.spop(e,tp,eg,ep,ev,re,r,rp)
	local race=e:GetLabel()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,c9910911.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp,race)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
