--断线-连接使- 泽洛
local s,id,o=GetID()
function s.initial_effect(c)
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
	--② be link material: draw 1
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_BE_MATERIAL)
	e2:SetCondition(s.drcon)
	e2:SetOperation(s.drop)
	c:RegisterEffect(e2)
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
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	if r~=REASON_LINK then return false end
	local p=e:GetHandler():GetOwner()
	return not (Duel.GetTurnPlayer()==p and Duel.IsMainPhase())
end
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local p=e:GetHandler():GetOwner()
	if Duel.GetFieldGroupCount(p,LOCATION_DECK,0)<=0 then return end
	Duel.Hint(HINT_CARD,0,id)
	if Duel.SelectYesNo(p,aux.Stringid(id,1)) then
		Duel.Draw(p,1,REASON_EFFECT)
	end
end
