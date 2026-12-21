--残霞流彩 极光
--c33330717
local s,id,o=GetID()
--33330700：本卡②赋予的「墓地发动的效果变成对方回合也能发动」标记（不给时限，只要还在墓地就有效）
s.GRANT=33330700
function s.initial_effect(c)
	--同调：「残霞」调整+调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,s.tunerfilter,s.nontunerfilter,1,99)
	c:EnableReviveLimit()
	--①：这张卡特殊召唤成功的场合才能发动。自己卡组上面4张卡除外。
	--    这个效果发动的回合，自己不能把除外的卡的效果发动
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.rmtoptg)
	e1:SetOperation(s.rmtopop)
	c:RegisterEffect(e1)
	--②：自己·对方的主要阶段，把场上的这张卡直到回合结束时除外才能发动，
	--    这个卡名以外自己被除外的1只「残霞」怪兽回到墓地，
	--    那只怪兽在墓地发动的效果变成对方回合也能发动的效果
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMING_MAIN_END)
	e2:SetCountLimit(1,id+10000)
	e2:SetCondition(s.rmcon)
	e2:SetCost(s.rmcost)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
end
--同调素材：「残霞」调整 / 调整以外的怪兽
function s.tunerfilter(c)
	return c:IsSetCard(0x555) and c:IsType(TYPE_TUNER)
end
function s.nontunerfilter(c)
	return c:IsType(TYPE_MONSTER) and not c:IsType(TYPE_TUNER)
end
--①：卡组上面4张卡除外
function s.rmtoptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,4,tp,LOCATION_DECK)
end
function s.rmtopop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetDecktopGroup(tp,4)
	if g:GetCount()>0 then
		if Duel.DisableShuffleCheck then Duel.DisableShuffleCheck() end
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	end
	--这个效果发动的回合，自己不能把除外的卡的效果发动
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(1,0)
	e1:SetValue(s.acfilter)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.acfilter(e,re,tp)
	return re:GetHandler():IsLocation(LOCATION_REMOVED)
end
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2
end
--②cost：把场上的这张卡直到回合结束时除外（临时除外，回合结束阶段回到场上）
function s.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	if Duel.Remove(c,POS_FACEUP,REASON_COST+REASON_TEMPORARY)~=0 then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetLabel(Duel.GetTurnCount())
		e1:SetLabelObject(c)
		e1:SetCondition(s.retcon)
		e1:SetOperation(s.retop)
		e1:SetReset(RESET_PHASE+PHASE_END)
		Duel.RegisterEffect(e1,tp)
	end
end
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	return tc:IsLocation(LOCATION_REMOVED) and tc:IsFaceup() and Duel.GetTurnCount()==e:GetLabel()
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	Duel.ReturnToField(tc)
end
function s.rmfilter(c)
	if c:IsLocation(LOCATION_DECK) then
		return not c:IsCode(id) and c:IsSetCard(0x555)
			and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
	end
	return not c:IsCode(id) and c:IsFaceup() and c:IsSetCard(0x555)
		and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_DECK+LOCATION_REMOVED,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK+LOCATION_REMOVED)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local tc=Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_DECK+LOCATION_REMOVED,0,1,1,nil):GetFirst()
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_GRAVE) then
		--那只怪兽在墓地发动的效果在对方回合也能发动（只要还留在墓地就一直有效）
		--带 EFFECT_FLAG_CLIENT_HINT + strings[4]，客户端会在那只怪兽上显示提示文本
		tc:RegisterFlagEffect(s.GRANT,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,4))
	end
end