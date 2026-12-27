--解密旋律
local cm,m,o=GetID()
function cm.initial_effect(c)
	--activate: search then become continuous
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(cm.thtg)
	e1:SetOperation(cm.activate)
	c:RegisterEffect(e1)
	--activate (as continuous)
	local e0a=Effect.CreateEffect(c)
	e0a:SetType(EFFECT_TYPE_ACTIVATE)
	e0a:SetCode(EVENT_FREE_CHAIN)
	e0a:SetCondition(cm.contcon)
	c:RegisterEffect(e0a)
	--evidence (faceup on field only)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e0:SetCode(EFFECT_ADD_SETCODE)
	e0:SetRange(LOCATION_SZONE)
	e0:SetValue(0xc624)
	e0:SetCondition(cm.contcon)
	c:RegisterEffect(e0)
	--immune remove
	local er=Effect.CreateEffect(c)
	er:SetType(EFFECT_TYPE_SINGLE)
	er:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	er:SetRange(LOCATION_SZONE)
	er:SetCode(EFFECT_CANNOT_REMOVE)
	er:SetCondition(cm.contcon)
	er:SetValue(1)
	c:RegisterEffect(er)
	--sp
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(cm.contcon)
	e2:SetTarget(cm.sptg)
	e2:SetOperation(cm.spop)
	c:RegisterEffect(e2)
	--quick
	local e3=e2:Clone()
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCondition(cm.qcon)
	c:RegisterEffect(e3)
end
function cm.contcon(e)
	local t=e:GetHandler():GetType()
	return (t&TYPE_SPELL)~=0 and (t&TYPE_CONTINUOUS)~=0
end
function cm.thfilter(c)
	return c:IsCode(60012387) and c:IsAbleToHand()
end
function cm.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND+CATEGORY_SEARCH,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)
end
function cm.activate(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,tp,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.BreakEffect()
		c:CancelToGrave()
		local ec=Effect.CreateEffect(c)
		ec:SetType(EFFECT_TYPE_SINGLE)
		ec:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		ec:SetCode(EFFECT_CHANGE_TYPE)
		ec:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		ec:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		c:RegisterEffect(ec)
	end
end
function cm.spfilter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsCanAddCounter(0x624,1) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function cm.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(cm.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
		and Duel.IsExistingMatchingCard(cm.ctfilter,tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function cm.ctfilter(c)
	return c:GetCounter(0x62d)>0
end
function cm.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=Duel.SelectMatchingCard(tp,cm.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp):GetFirst()
	if not tc then return end
	if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	local ne=Effect.CreateEffect(e:GetHandler())
	ne:SetType(EFFECT_TYPE_SINGLE)
	ne:SetCode(EFFECT_CANNOT_ACTIVATE)
	ne:SetValue(function(er) return er:GetHandler()==tc end)
	ne:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(ne)
	local cg=Duel.GetMatchingGroup(cm.ctfilter,tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,0,nil)
	if #cg>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local cc=cg:Select(tp,1,1,nil):GetFirst()
		if cc then cc:RemoveCounter(tp,0x62d,1,REASON_EFFECT) end
	end
	Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end
function cm.qcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsPlayerAffectedByEffect(tp,60012324)
end
