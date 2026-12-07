--花火与幽灵少女
function c43990890.initial_effect(c)
	aux.AddCodeList(c,43990899)
	c:EnableCounterPermit(0x511)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c43990890.target)
	e1:SetOperation(c43990890.activate)
	c:RegisterEffect(e1)
	--move
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,43990890)
	e2:SetTarget(c43990890.seqtg)
	e2:SetOperation(c43990890.seqop)
	c:RegisterEffect(e2)
	--add counter
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAIN_SOLVING)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_FZONE)
	e3:SetOperation(c43990890.ctop)
	c:RegisterEffect(e3)
end
function c43990890.thfilter(c)
	return aux.IsCodeListed(c,43990899) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function c43990890.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c43990890.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c43990890.activate(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,c43990890.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
function c43990890.tfilter(c)
	local seq=c:GetSequence()
	local tp=c:GetControler()
	if seq>4 then return false end
	return (seq>0 and Duel.CheckLocation(tp,LOCATION_MZONE,seq-1))
		or (seq<4 and Duel.CheckLocation(tp,LOCATION_MZONE,seq+1))
end
function c43990890.seqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c43990890.tfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(c43990890.tfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(43990890,0))
	Duel.SelectTarget(tp,c43990890.tfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
function c43990890.seqop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local seq=tc:GetSequence()
	if seq>4 then return end
	local flag=0
	local p=tc:GetControler()
	if seq>0 and Duel.CheckLocation(p,LOCATION_MZONE,seq-1) then flag=flag|(1<<(seq-1)) end
	if seq<4 and Duel.CheckLocation(p,LOCATION_MZONE,seq+1) then flag=flag|(1<<(seq+1)) end
	if flag==0 then return end
	if p~=tp then flag=flag<<16 end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)
	local s=Duel.SelectField(tp,1,LOCATION_MZONE,LOCATION_MZONE,~flag)
	if p~=tp then s=s>>16 end
	local nseq=math.log(s,2)
	Duel.MoveSequence(tc,nseq)
end
function c43990890.spfilter(c,e,tp)
	return c:IsCode(43990892) and c:IsCanBeSpecialSummoned(e,0,tp,true,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function c43990890.ctop(e,tp,eg,ep,ev,re,r,rp)
	local code,p=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_CODE,CHAININFO_TRIGGERING_CONTROLER)
	if code~=43990899 or p~=tp or not e:GetHandler():AddCounter(0x511,1) then return end
	local b1=Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)>0 and e:GetHandler():IsCanRemoveCounter(tp,0x511,6,REASON_EFFECT)
	local b2=Duel.IsPlayerCanDraw(tp,1) and e:GetHandler():IsCanRemoveCounter(tp,0x511,8,REASON_EFFECT)
	local b3=Duel.IsExistingMatchingCard(c43990890.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) and e:GetHandler():IsCanRemoveCounter(tp,0x511,15,REASON_EFFECT)
	if not (b1 or b2 or b3) then return end
	local ct=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(43990890,1),6},
		{b2,aux.Stringid(43990890,2),8},
		{b3,aux.Stringid(43990890,3),15},
		{true,aux.Stringid(43990890,4),0})
	if ct==0 then return else Duel.BreakEffect() e:GetHandler():RemoveCounter(tp,0x511,ct,REASON_EFFECT) end
	if ct==6 then
		local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
		if #g>1 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
			g=g:Select(tp,1,1,nil)
		end
		Duel.HintSelection(g)
		Duel.Destroy(g,REASON_EFFECT)
	elseif ct==8 then
		Duel.Draw(tp,1,REASON_EFFECT)
	elseif ct==15 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sg=Duel.SelectMatchingCard(tp,c43990890.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
		Duel.SpecialSummon(sg,0,tp,tp,true,false,POS_FACEUP)
	end
end
