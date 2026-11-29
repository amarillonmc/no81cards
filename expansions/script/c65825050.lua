--断点-连接使- 布莱克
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
	aux.AddLinkProcedure(c,nil,2,99,s.matcheck)
	--① link summoned outside own main phase: return up to 5 cards among both players' face-up extra deck, graveyard and banished cards to the deck
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.acon)
	e1:SetOperation(s.aop)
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
function s.acon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsSummonType(SUMMON_TYPE_LINK) then return false end
	local p=c:GetControler()
	return not (Duel.GetTurnPlayer()==p and Duel.IsMainPhase())
end
function s.rfilter(c)
	if c:IsLocation(LOCATION_EXTRA) then return c:IsFaceup() end
	return true
end
function s.aop(e,tp,eg,ep,ev,re,r,rp)
	local p=e:GetHandler():GetControler()
	local loc=LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED
	if not Duel.IsExistingMatchingCard(s.rfilter,p,loc,loc,1,nil) then return end
	local g=Duel.GetMatchingGroup(s.rfilter,p,loc,loc,nil)
	if not Duel.SelectYesNo(p,aux.Stringid(id,0)) then return end
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,p,HINTMSG_TODECK)
	local sg=Duel.SelectMatchingCard(p,s.rfilter,p,loc,loc,0,5,nil)
	if sg:GetCount()>0 then
		Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_CARD,0,id)
	if c:IsPreviousLocation(LOCATION_ONFIELD) and not c:IsLocation(LOCATION_EXTRA) then
		Duel.SendtoDeck(c,nil,SEQ_DECKBOT,REASON_EFFECT)
	end
end
