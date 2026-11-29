--悖论-连接使- 艾尼格玛
local s,id,o=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	--②: this card that leaves the field returns to the Extra Deck (declared in initial_effect)
	local e9=Effect.CreateEffect(c)
	e9:SetType(EFFECT_TYPE_SINGLE)
	e9:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e9:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
	e9:SetValue(LOCATION_DECK)
	c:RegisterEffect(e9)
	aux.AddLinkProcedure(c,nil,2,2,s.matcheck)
	--① link summoned outside own main phase: add 1 "-Connector-" card from deck to hand
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.thcon)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	--② return this card to the Extra Deck if it leaves the field
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetOperation(s.retop)
	c:RegisterEffect(e2)
end
function s.matcheck(g,lc,tp)
	return g:IsExists(Card.IsSetCard,1,nil,0x9a32)
end
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsSummonType(SUMMON_TYPE_LINK) then return false end
	local p=c:GetControler()
	return not (Duel.GetTurnPlayer()==p and Duel.IsMainPhase())
end
function s.thfilter(c)
	return c:IsSetCard(0x9a32) and c:IsAbleToHand()
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local p=e:GetHandler():GetControler()
	if not Duel.IsExistingMatchingCard(s.thfilter,p,LOCATION_DECK,0,1,nil) then return end
	if not Duel.SelectYesNo(p,aux.Stringid(id,0)) then return end
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(p,s.thfilter,p,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-p,g)
	end
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_CARD,0,id)
	if c:IsPreviousLocation(LOCATION_ONFIELD) and not c:IsLocation(LOCATION_EXTRA) then
		Duel.SendtoDeck(c,nil,SEQ_DECKBOT,REASON_EFFECT)
	end
end
