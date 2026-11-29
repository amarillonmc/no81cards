--期待中的夏夜
function c43990896.initial_effect(c)
	aux.AddCodeList(c,43990899)
	--set
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAIN_SOLVED)
	e1:SetRange(LOCATION_HAND)
	e1:SetOperation(c43990896.setop)
	c:RegisterEffect(e1)
	--to hand
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c43990896.thtg)
	e2:SetOperation(c43990896.thop)
	c:RegisterEffect(e2)
	--indes
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(LOCATION_ONFIELD,0)
	e3:SetTarget(aux.TargetBoolFunction(aux.IsCodeListed,43990899))
	e3:SetValue(aux.indoval)
	c:RegisterEffect(e3)
	--cannot be target
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e4:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetTargetRange(LOCATION_ONFIELD,0)
	e4:SetTarget(aux.TargetBoolFunction(aux.IsCodeListed,43990899))
	e4:SetValue(aux.tgoval)
	c:RegisterEffect(e4)
end
function c43990896.cfilter(c,tp)
	local seq=aux.GetColumn(c,tp)
	return c:IsCode(43990899) and Duel.CheckLocation(tp,LOCATION_SZONE,seq)
end
function c43990896.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(c43990896.cfilter,tp,LOCATION_MZONE,0,nil,tp)
	if Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_CODE)==43990899 and #g>0 and Duel.SelectEffectYesNo(tp,c) then
		local seq=0
		for tc in aux.Next(g) do
			local ct=aux.GetColumn(tc,tp)
			if bit.band(seq,2^ct)~=2^ct and Duel.CheckLocation(tp,LOCATION_SZONE,ct) then seq=seq+2^ct end
		end
		Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true,seq)
	end
end
function c43990896.thfilter(c,chk)
	return aux.IsCodeListed(c,43990899) and not c:IsCode(43990896) and c:IsAbleToHand() and (chk==0 or aux.NecroValleyFilter()(c))-- and c:IsFaceupEx() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
function c43990896.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c43990896.thfilter,tp,LOCATION_DECK,0,1,nil,0) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c43990896.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tc=Duel.SelectMatchingCard(tp,c43990896.thfilter,tp,LOCATION_DECK,0,1,1,nil,1):GetFirst()
	if not tc then return end
	--Duel.HintSelection(Group.FromCards(tc))
	Duel.SendtoHand(tc,nil,REASON_EFFECT)
	Duel.ConfirmCards(1-tp,tc)
	--if not tc:IsLocation(LOCATION_HAND) or not Duel.SelectYesNo(tp,aux.Stringid(43990896,2)) then return end
end
