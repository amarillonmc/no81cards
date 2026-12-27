--收集的显现
local cm,m,o=GetID()
function cm.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
	e1:SetTarget(cm.tg)
	e1:SetOperation(cm.op)
	c:RegisterEffect(e1)
end
function cm.thfilter(c)
	return c:IsCode(60012387) and c:IsAbleToHand()
end
function cm.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ph=Duel.GetCurrentPhase()
	local turn=Duel.GetTurnPlayer()
	if chk==0 then
		if turn==tp and (ph==PHASE_MAIN1 or ph==PHASE_MAIN2) then
			return Duel.IsExistingMatchingCard(cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
		elseif turn==1-tp and (ph==PHASE_MAIN1 or ph==PHASE_MAIN2) then
			return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) and Duel.GetFieldGroupCount(tp,0,LOCATION_HAND+LOCATION_DECK)>0
		elseif ph==PHASE_BATTLE or ph==PHASE_BATTLE_START or ph==PHASE_BATTLE_STEP or ph==PHASE_DAMAGE or ph==PHASE_DAMAGE_CAL then
			return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil)
		else
			return Duel.IsPlayerCanDraw(tp,1) and Duel.IsPlayerCanDraw(1-tp,1)
		end
	end
	if turn==tp and (ph==PHASE_MAIN1 or ph==PHASE_MAIN2) then
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)
	elseif turn==1-tp and (ph==PHASE_MAIN1 or ph==PHASE_MAIN2) then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_MZONE)
	elseif ph==PHASE_BATTLE or ph==PHASE_BATTLE_START or ph==PHASE_BATTLE_STEP or ph==PHASE_DAMAGE or ph==PHASE_DAMAGE_CAL then
		Duel.SetOperationInfo(0,CATEGORY_ATKCHANGE,nil,1,tp,LOCATION_MZONE)
	else
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,PLAYER_ALL,1)
	end
end
function cm.op(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	local turn=Duel.GetTurnPlayer()
	if turn==tp and (ph==PHASE_MAIN1 or ph==PHASE_MAIN2) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
		if g:GetCount()>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	elseif turn==1-tp and (ph==PHASE_MAIN1 or ph==PHASE_MAIN2) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local tc=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_MZONE,1,1,nil):GetFirst()
		if not tc then return end
		local hg=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
		local dg=Duel.GetFieldGroup(tp,0,LOCATION_DECK)
		Duel.ConfirmCards(tp,hg)
		Duel.ConfirmCards(tp,dg)
		local g=Group.CreateGroup()
		g:AddCard(tc)
		local code=tc:GetCode()
		local same=hg:Filter(Card.IsCode,nil,code)
		same:Merge(dg:Filter(Card.IsCode,nil,code))
		g:Merge(same)
		Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT)
		Duel.ShuffleHand(1-tp)
	elseif ph==PHASE_BATTLE or ph==PHASE_BATTLE_START or ph==PHASE_BATTLE_STEP or ph==PHASE_DAMAGE or ph==PHASE_DAMAGE_CAL then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
		local tc=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
		if not tc then return end
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(tc:GetAttack()*2)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_FIELD)
		e2:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
		e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
		e2:SetTarget(cm.atktg)
		e2:SetLabelObject(tc)
		e2:SetReset(RESET_PHASE+PHASE_END)
		Duel.RegisterEffect(e2,tp)
	else
		Duel.Draw(tp,1,REASON_EFFECT)
		Duel.Draw(1-tp,1,REASON_EFFECT)
	end
end
function cm.atktg(e,c)
	return c~=e:GetLabelObject()
end
