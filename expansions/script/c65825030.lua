--递归-连接使- 雷卡西翁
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
	aux.AddLinkProcedure(c,nil,1,1)
	--cannot be link summoned during the summoning player's own main phase
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetValue(s.splimit)
	c:RegisterEffect(e0)
	--② return this card to the Extra Deck if it leaves the field
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_LEAVE_FIELD)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetOperation(s.retop)
	c:RegisterEffect(e1)
end
function s.splimit(e,se,sp,st)
	-- EFFECT_SPSUMMON_CONDITION 的值函数参数是 (e,sumplayer,sumtype,sumpos,toplayer)
	if sp&SUMMON_TYPE_LINK~=SUMMON_TYPE_LINK then return end
	return not (se==Duel.GetTurnPlayer() and Duel.IsMainPhase())
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_CARD,0,id)
	if c:IsPreviousLocation(LOCATION_ONFIELD) and not c:IsLocation(LOCATION_EXTRA) then
		Duel.SendtoDeck(c,nil,SEQ_DECKBOT,REASON_EFFECT)
	end
end
