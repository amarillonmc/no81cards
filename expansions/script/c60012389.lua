--弑神现场
local cm,m,o=GetID()
function cm.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(cm.tg)
	e1:SetOperation(cm.op)
	c:RegisterEffect(e1)
end
function cm.thfilter(c)
	return c:IsCode(60012387) and c:IsAbleToHand()
end
function cm.hasth(tp)
	return Duel.IsExistingMatchingCard(cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
end
function cm.canA(tp)
	return cm.hasth(tp) and Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_MZONE,0,1,nil)
end
function cm.canB(tp)
	return cm.hasth(tp)
		and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_MZONE,1,nil)
		and Duel.GetLocationCount(1-tp,LOCATION_SZONE)>0
end
function cm.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return cm.canA(tp) or cm.canB(tp) end
	if cm.canA(tp) and cm.canB(tp) then
		Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,0,tp,0)
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,1-tp,0)
	end
end
function cm.op(e,tp,eg,ep,ev,re,r,rp)
	local a,b=cm.canA(tp),cm.canB(tp)
	if not a and not b then return end
	local sel=0
	if a and b then sel=Duel.SelectOption(tp,aux.Stringid(m,0),aux.Stringid(m,1))
	elseif b then sel=1 end
	if sel==0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local mg=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_MZONE,0,1,1,nil)
		if #mg==0 then return end
		Duel.SendtoGrave(mg,REASON_EFFECT)
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local rg=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_MZONE,1,1,nil)
		if #rg==0 then return end
		Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local sg=Duel.SelectMatchingCard(tp,cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	if #sg==0 then return end
	local tc=sg:GetFirst()
	if sel==0 then
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,tc)
	else
		if Duel.MoveToField(tc,tp,1-tp,LOCATION_SZONE,POS_FACEUP,true) then
			Duel.Hint(HINT_CARD,0,tc:GetOriginalCode())
			local te=tc:GetActivateEffect()
			if te then
				local op=te:GetOperation()
				if op then op(te,1-tp,eg,ep,ev,re,r,rp) end
			end
		end
	end
end
