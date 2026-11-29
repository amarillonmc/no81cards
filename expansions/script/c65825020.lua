--二重-连接使- 多普鲁
local s,id,o=GetID()
function s.initial_effect(c)
	--mark cards sent to the graveyard this turn
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e0:SetCode(EVENT_TO_GRAVE)
	e0:SetOperation(s.markop)
	Duel.RegisterEffect(e0,0)
	--① summon this card from hand
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetTarget(s.sumtg)
	e1:SetOperation(s.sumop)
	c:RegisterEffect(e1)
	--② be link material: add 1 card sent to the graveyard this turn to the owner's hand
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_BE_MATERIAL)
	e2:SetCondition(s.thcon)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
function s.markop(e,tp,eg,ep,ev,re,r,rp)
	local g=eg:Filter(function(x) return x:GetFlagEffect(id)==0 end,nil)
	for tc in aux.Next(g) do
		tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	end
end
function s.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsSummonable(true,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,0,0)
end
function s.sumop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 先上锁：Duel.Summon 是 yield 型函数，之后写的代码会在召唤生效前执行
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(1,0)
	e1:SetCondition(s.discon)
	e1:SetValue(s.actlimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(s.watchcon)
	e2:SetOperation(s.watchop)
	e2:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e2,0)
	Duel.Summon(tp,c,true,nil)
end
function s.actlimit(e,re,tp)
	return true
end
function s.discon(e)
	local c=e:GetHandler()
	local tp=e:GetHandlerPlayer()
	if Duel.GetFlagEffect(tp,65825000)~=0 then return false end
	return c:IsLocation(LOCATION_MZONE) or c:IsPreviousLocation(LOCATION_MZONE)
end
function s.lfilter(c)
	return c:IsSummonType(SUMMON_TYPE_LINK)
end
function s.watchcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.lfilter,1,nil)
end
function s.watchop(e,tp,eg,ep,ev,re,r,rp)
	local g=eg:Filter(s.lfilter,nil)
	local p=g:GetFirst():GetControler()
	if Duel.GetFlagEffect(p,65825000)==0 then
		Duel.RegisterFlagEffect(p,65825000,RESET_PHASE+PHASE_END,0,1)
	end
end
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	if r~=REASON_LINK then return false end
	local p=e:GetHandler():GetOwner()
	return not (Duel.GetTurnPlayer()==p and Duel.IsMainPhase())
end
function s.thfilter(c)
	return c:IsLocation(LOCATION_GRAVE) and c:GetFlagEffect(id)>0 and c:IsAbleToHand()
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local p=e:GetHandler():GetOwner()
	if not Duel.IsExistingMatchingCard(s.thfilter,p,LOCATION_GRAVE,LOCATION_GRAVE,1,nil) then return end
	if not Duel.SelectYesNo(p,aux.Stringid(id,1)) then return end
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(p,s.thfilter,p,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-p,g)
	end
end
