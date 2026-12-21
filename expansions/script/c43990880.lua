--醉手夜客
function c43990880.initial_effect(c)
	--xyz summon
	aux.AddXyzProcedure(c,nil,4,2)
	c:EnableReviveLimit()
	--xyz summon
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(43990880,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_REMOVE)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetRange(LOCATION_EXTRA)
	e1:SetCondition(c43990880.xcon)
	e1:SetTarget(c43990880.xtg)
	e1:SetOperation(c43990880.xop)
	c:RegisterEffect(e1)
	--lp
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_REMOVE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetOperation(c43990880.lpop)
	c:RegisterEffect(e2)
	--Apply
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(43990880,2))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,43990880)
	e3:SetCondition(c43990880.thcon)
	e3:SetTarget(c43990880.thtg)
	e3:SetOperation(c43990880.thop)
	c:RegisterEffect(e3)
end
function c43990880.chkfilter(c,p)
	return c:IsControler(p) and c:GetReasonPlayer()==p
end
function c43990880.xcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsControler,1,nil,1-tp) and rp~=tp
end
function c43990880.xtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local g=Duel.GetFieldGroup(tp,LOCATION_HAND+LOCATION_MZONE,0)
	if chk==0 then return c:IsXyzSummonable(g) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function c43990880.xop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetFieldGroup(tp,LOCATION_HAND+LOCATION_MZONE,0)
	if c:IsRelateToChain() then
		Duel.XyzSummon(tp,c,g,2,2)
	end
end
function c43990880.lpop(e,tp,eg,ep,ev,re,r,rp)
	if rp~=tp and re:IsActivated() then
		Duel.SetLP(rp,Duel.GetLP(rp)-500)
	end
end
function c43990880.thcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and Duel.GetFieldGroupCount(tp,0,LOCATION_GRAVE+LOCATION_REMOVED)>=5
end
function c43990880.thfilter(c,chk)
	return c:IsCode(43990879) and c:IsAbleToHand()
end
function c43990880.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c43990880.thfilter,tp,LOCATION_DECK,0,1,nil,0) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c43990880.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tc=Duel.SelectMatchingCard(tp,c43990880.thfilter,tp,LOCATION_DECK,0,1,1,nil,1):GetFirst()
	if tc and Duel.SendtoHand(tc,nil,REASON_EFFECT)~=0 then
		Duel.ConfirmCards(1-tp,tc)
		local e1=Effect.CreateEffect(e:GetHandler())	
		e1:SetDescription(aux.Stringid(43990880,3))
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_PUBLIC)
		e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetDescription(aux.Stringid(43990880,4))
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_QP_ACT_IN_NTPHAND)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
end
