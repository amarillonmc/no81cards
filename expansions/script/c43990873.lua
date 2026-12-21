--象征世界的会面
function c43990873.initial_effect(c)
	--leavl field
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e0:SetCode(EVENT_CHAIN_SOLVING)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetRange(0xff)
	e0:SetCondition(c43990873.lfcon)
	e0:SetOperation(c43990873.lfop)
	c:RegisterEffect(e0)
	--activate
	local e1=Effect.CreateEffect(c)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c43990873.target)
	e1:SetOperation(c43990873.activate)
	c:RegisterEffect(e1)
	--destroy replace
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,43990873+1)
	e2:SetTarget(c43990873.reptg)
	e2:SetValue(c43990873.repval)
	e2:SetOperation(c43990873.repop)
	c:RegisterEffect(e2)
end
function c43990873.lfcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c==re:GetHandler() and (not c:IsOnField() or not c:IsRelateToEffect(re))-- and re:IsActivated()
end
function c43990873.spfilter(c,e,tp)
	return c:IsSetCard(0x3511) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and aux.NecroValleyFilter()(c)
end
function c43990873.lfop(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.SelectYesNo(tp,aux.Stringid(43990873,2)) then return end
	Duel.Hint(HINT_CARD,0,43990873)
	Duel.Hint(HINT_SELECTMSG,rp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(rp,c43990873.spfilter,rp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,rp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
function c43990873.xyzfilter(c,tp)
	local res=c:IsXyzSummonable(nil)
	if res then return true
	elseif c:IsSetCard(0x3511) then
		for tc in aux.Next(Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)) do
			tc:RegisterFlagEffect(43990873,RESET_EVENT+RESETS_STANDARD,0,1)
		end
		local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,LOCATION_MZONE)
		res=c:IsXyzSummonable(g)
		for tc in aux.Next(Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)) do
			tc:ResetFlagEffect(43990873)
		end
	end
	return res
end
function c43990873.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c43990873.xyzfilter,tp,LOCATION_EXTRA,0,1,nil,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function c43990873.gcheck(mg,sc)
	return sc:IsXyzSummonable(mg,#mg,#mg)
end
function c43990873.activate(e,tp,eg,ep,ev,re,r,rp)
	local sg=Duel.GetMatchingGroup(c43990873.xyzfilter,tp,LOCATION_EXTRA,0,nil,tp)
	if sg:GetCount()>0 then
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
		--
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sc=sg:Select(tp,1,1,nil):GetFirst()
		if sc:IsSetCard(0x3511) then
			for tc in aux.Next(Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)) do
				tc:RegisterFlagEffect(43990873,RESET_EVENT+RESETS_STANDARD,0,1)
			end
			g:Merge(Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil))
		end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
		local mg=g:SelectSubGroup(tp,c43990873.gcheck,false,1,#g,sc)
		if sc:IsSetCard(0x3511) then
			for tc in aux.Next(Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)) do
				tc:ResetFlagEffect(43990873)
			end
		end
		Duel.XyzSummon(tp,sc,mg,#mg,#mg)
	end
end
function c43990873.repfilter(c,tp)
	return c:IsSetCard(0x3511) and c:IsOnField() and c:IsFaceup() and c:IsControler(tp) and c:IsReason(REASON_EFFECT+REASON_BATTLE) and not c:IsReason(REASON_REPLACE)
end
function c43990873.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToDeck() and eg:IsExists(c43990873.repfilter,1,nil,tp) end
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
function c43990873.repval(e,c)
	return c43990873.repfilter(c,e:GetHandlerPlayer())
end
function c43990873.repop(e,tp,eg,ep,ev,re,r,rp)
	Duel.SendtoDeck(e:GetHandler(),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
