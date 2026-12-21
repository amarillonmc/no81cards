--基因重塑
function c9911841.initial_effect(c)
	aux.AddCodeList(c,9910871)
	--activate
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	--spsummon
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(9911841,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,9911841)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetTarget(c9911841.sptg)
	e2:SetOperation(c9911841.spop)
	c:RegisterEffect(e2)
	--set
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(9911841,1))
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,9911842)
	e3:SetCondition(c9911841.setcon)
	e3:SetTarget(c9911841.settg)
	e3:SetOperation(c9911841.setop)
	c:RegisterEffect(e3)
end
function c9911841.spfilter1(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false) and not c:IsRace(Duel.GetFlagEffectLabel(tp,9911841))
		and Duel.IsExistingTarget(c9911841.spfilter2,tp,0,LOCATION_GRAVE,1,nil,e,tp,c:GetRace())
end
function c9911841.spfilter2(c,e,tp,rc)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false) and not c:IsRace(Duel.GetFlagEffectLabel(tp,9911841)) and not c:IsRace(rc)
end
function c9911841.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>1 and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		and Duel.IsExistingTarget(c9911841.spfilter1,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g1=Duel.SelectTarget(tp,c9911841.spfilter1,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	local rc1=g1:GetFirst():GetRace()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g2=Duel.SelectTarget(tp,c9911841.spfilter2,tp,0,LOCATION_GRAVE,1,1,nil,e,tp,rc1)
	local rc2=g2:GetFirst():GetRace()
	local label=Duel.GetFlagEffectLabel(tp,9911841)
	if label then
		Duel.SetFlagEffectLabel(tp,9911841,label|rc1|rc2)
	else
		Duel.RegisterFlagEffect(tp,9911841,0,0,1,rc1|rc2)
	end
	g1:Merge(g2)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g1,2,0,0)
end
function c9911841.spop(e,tp,eg,ep,ev,re,r,rp)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	local g=Duel.GetTargetsRelateToChain():Filter(aux.NecroValleyFilter(),nil)
	if g:GetCount()>=2 and ft>=2 and Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	local sg=g
	if g:GetCount()>ft then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		sg=g:Select(tp,ft,ft,nil)
	end
	Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
end
function c9911841.cfilter(c,tp)
	return c:IsFaceup() and aux.IsCodeListed(c,9910871)
end
function c9911841.setcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c9911841.cfilter,1,nil,tp)
end
function c9911841.setfilter(c)
	return c:IsFaceupEx() and c:IsCode(9910871) and c:IsSSetable()
end
function c9911841.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c9911841.setfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
end
function c9911841.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c9911841.setfilter),tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	local tc=g:GetFirst()
	if tc and Duel.SSet(tp,tc)~=0 then
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(9911841,2))
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
		if tc:IsType(TYPE_QUICKPLAY) then
			e1:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
		else
			e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
		end
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
