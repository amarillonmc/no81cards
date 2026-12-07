--自我的幽影
function c43990891.initial_effect(c)
	aux.AddCodeList(c,43990899)
	--set
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAIN_SOLVED)
	e1:SetRange(LOCATION_HAND)
	e1:SetOperation(c43990891.setop)
	c:RegisterEffect(e1)
	--disable
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(c43990891.discon)
	e2:SetOperation(c43990891.disop)
	c:RegisterEffect(e2)
	--destroy
	local e3=Effect.CreateEffect(c)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,43990891)
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(c43990891.destg)
	e3:SetOperation(c43990891.desop)
	c:RegisterEffect(e3)
end
function c43990891.cfilter(c,tp)
	local seq=aux.GetColumn(c,tp)
	return c:IsCode(43990899) and Duel.CheckLocation(tp,LOCATION_SZONE,seq)
end
function c43990891.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(c43990891.cfilter,tp,LOCATION_MZONE,0,nil,tp)
	if Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_CODE)==43990899 and #g>0 and Duel.SelectEffectYesNo(tp,c) then
		local seq=0
		for tc in aux.Next(g) do
			local ct=aux.GetColumn(tc,tp)
			if bit.band(seq,2^ct)~=2^ct and Duel.CheckLocation(tp,LOCATION_SZONE,ct) then seq=seq+2^ct end
		end
		Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true,seq)
	end
end
function c43990891.discon(e,tp,eg,ep,ev,re,r,rp)
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return ep~=tp and (loc&(LOCATION_HAND+LOCATION_ONFIELD))~=0 and not re:GetHandler():IsRelateToEffect(re) and e:GetHandler():GetFlagEffect(43990891)==0
end
function c43990891.disop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_CARD,0,43990891)
	Duel.NegateEffect(ev)
	e:GetHandler():RegisterFlagEffect(43990891,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(43990891,2))
end
function c43990891.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
	if chk==0 then return #g>0 end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function c43990891.desop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
	if #g==0 then return end
	if #g>1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		g=g:Select(tp,1,1,nil)
	end
	Duel.HintSelection(g)
	Duel.Destroy(g,REASON_EFFECT)
end
