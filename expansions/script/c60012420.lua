--诺茵华薇儿的审讯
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
	--ct
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,0))
	e2:SetCategory(CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(cm.contcon)
	e2:SetTarget(cm.cttg)
	e2:SetOperation(cm.ctop)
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
function cm.ctfilter2(c)
	return c:IsFaceup() and c:IsCanAddCounter(0x624,1)
end
function cm.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(cm.ctfilter2,tp,LOCATION_MZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(cm.ctsource,tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,tp,0x624)
end
function cm.ctsource(c)
	return c:GetCounter(0x62d)>0
end
function cm.ctop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_COUNTER)
	local tc=Duel.SelectMatchingCard(tp,cm.ctfilter2,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
	if not tc then return end
	tc:AddCounter(0x624,1) Duel.RegisterFlagEffect(tp,60002148,0,0,1)
	local cg=Duel.GetMatchingGroup(cm.ctsource,tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,0,nil)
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
