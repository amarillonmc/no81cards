--虚实与血的真相
function c43990889.initial_effect(c)
	aux.AddCodeList(c,43990899)
	--set
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAIN_SOLVED)
	e1:SetRange(LOCATION_HAND)
	e1:SetOperation(c43990889.setop)
	c:RegisterEffect(e1)
	--destroy
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(43990889,0))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c43990889.destg)
	e2:SetOperation(c43990889.desop)
	c:RegisterEffect(e2)
	--destroy
	local e3=Effect.CreateEffect(c)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(c43990889.actg)
	e3:SetOperation(c43990889.acop)
	c:RegisterEffect(e3)
end
function c43990889.cfilter(c,tp)
	local seq=aux.GetColumn(c,tp)
	return c:IsCode(43990899) and Duel.CheckLocation(tp,LOCATION_SZONE,seq)
end
function c43990889.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(c43990889.cfilter,tp,LOCATION_MZONE,0,nil,tp)
	if Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_CODE)==43990899 and #g>0 and Duel.SelectEffectYesNo(tp,c) then
		local seq=0
		for tc in aux.Next(g) do
			local ct=aux.GetColumn(tc,tp)
			if bit.band(seq,2^ct)~=2^ct and Duel.CheckLocation(tp,LOCATION_SZONE,ct) then seq=seq+2^ct end
		end
		Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true,seq)
	end
end
function c43990889.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) and (Duel.IsPlayerCanDraw(tp,1) or not Duel.IsExistingMatchingCard(c43990889.chkfilter,tp,LOCATION_ONFIELD,0,1,nil)) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectTarget(tp,nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function c43990889.chkfilter(c)
	return c:IsCode(43990899) and c:IsFaceup()
end
function c43990889.desop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToChain() or Duel.Destroy(tc,REASON_EFFECT)==0 then return end
	if Duel.IsExistingMatchingCard(c43990889.chkfilter,tp,LOCATION_ONFIELD,0,1,nil) then
		if Duel.IsPlayerCanDraw(tp,1) then Duel.BreakEffect() end
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
function c43990889.acfilter(c,tp)
	return c:IsType(TYPE_FIELD) and c:GetActivateEffect():IsActivatable(tp,true,true)
end
function c43990889.actg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c43990889.acfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,tp) end
	if not Duel.CheckPhaseActivity() then e:SetLabel(1) else e:SetLabel(0) end
end
function c43990889.acop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==1 then Duel.RegisterFlagEffect(tp,15248873,RESET_CHAIN,0,1) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
	local tc=Duel.SelectMatchingCard(tp,c43990889.acfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,tp):GetFirst()
	Duel.ResetFlagEffect(tp,15248873)
	if tc then
		local te=tc:GetActivateEffect()
		local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
		if fc then
			Duel.SendtoGrave(fc,REASON_RULE)
			Duel.BreakEffect()
		end
		Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
		te:UseCountLimit(tp,1,true)
		local tep=tc:GetControler()
		local cost=te:GetCost()
		if cost then cost(te,tep,eg,ep,ev,re,r,rp,1) end
		Duel.RaiseEvent(tc,4179255,te,0,tp,tp,Duel.GetCurrentChain())
	end
end
