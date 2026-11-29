--片刻的休憩
function c43990895.initial_effect(c)
	aux.AddCodeList(c,43990899)
	--set
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAIN_SOLVED)
	e1:SetRange(LOCATION_HAND)
	e1:SetOperation(c43990895.setop)
	c:RegisterEffect(e1)
	--select
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(43990895,1))
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_RECOVER+CATEGORY_TOHAND+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(c43990895.slcon)
	e2:SetTarget(c43990895.sltg)
	e2:SetOperation(c43990895.slop)
	c:RegisterEffect(e2)
end
function c43990895.cfilter(c,tp)
	local seq=aux.GetColumn(c,tp)
	return c:IsCode(43990899) and Duel.CheckLocation(tp,LOCATION_SZONE,seq)
end
function c43990895.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(c43990895.cfilter,tp,LOCATION_MZONE,0,nil,tp)
	if Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_CODE)==43990899 and #g>0 and Duel.SelectEffectYesNo(tp,c) then
		local seq=0
		for tc in aux.Next(g) do
			local ct=aux.GetColumn(tc,tp)
			if bit.band(seq,2^ct)~=2^ct and Duel.CheckLocation(tp,LOCATION_SZONE,ct) then seq=seq+2^ct end
		end
		Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true,seq)
	end
end
function c43990895.confilter(c,tp)
	return aux.IsCodeListed(c,43990899)-- and c:IsPreviousControler(tp)
		and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEUP)
		--and c:GetReasonPlayer()==1-tp and not c:IsReason(REASON_RULE)
end
function c43990895.slcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c43990895.confilter,1,nil,tp) and not eg:IsContains(e:GetHandler())
end
function c43990895.thfilter(c,chk)
	return aux.IsCodeListed(c,43990899) and c:IsFaceupEx() and c:IsAbleToHand() and (chk==0 or aux.NecroValleyFilter()(c))
end
function c43990895.sltg(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.IsPlayerCanDraw(tp,1) and Duel.GetFlagEffect(tp,43990895)==0
	local b2=Duel.GetFlagEffect(tp,43990895+1)==0
	local b3=Duel.IsExistingMatchingCard(c43990895.thfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil,0) and Duel.GetFlagEffect(tp,43990895+2)==0
	if chk==0 then return b1 or b2 or b3 end
end
function c43990895.slop(e,tp,eg,ep,ev,re,r,rp)
	local b1=Duel.IsPlayerCanDraw(tp,1) and Duel.GetFlagEffect(tp,43990895)==0
	local b2=Duel.GetFlagEffect(tp,43990895+1)==0
	local b3=Duel.IsExistingMatchingCard(c43990895.thfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil,1) and Duel.GetFlagEffect(tp,43990895+2)==0
	if not (b1 or b2 or b3) then return end
	local op=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(43990895,1)},
		{b2,aux.Stringid(43990895,2)},
		{b3,aux.Stringid(43990895,3)})
	if op==1 then
		Duel.Draw(tp,1,REASON_EFFECT)
		Duel.RegisterFlagEffect(tp,43990895,RESET_PHASE+PHASE_END,0,1)
	elseif op==2 then
		Duel.Recover(tp,2000,REASON_EFFECT)
		Duel.RegisterFlagEffect(tp,43990895+1,RESET_PHASE+PHASE_END,0,1)
	elseif op==3 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
		local g=Duel.SelectMatchingCard(tp,c43990895.thfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,1,nil,1)
		Duel.HintSelection(g)
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.RegisterFlagEffect(tp,43990895+2,RESET_PHASE+PHASE_END,0,1)
	end
end
