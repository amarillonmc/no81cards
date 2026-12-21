--纸信圈儿
function c43990871.initial_effect(c)
	--token
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(43990871,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,43990871)
	e1:SetTarget(c43990871.sptg)
	e1:SetOperation(c43990871.spop)
	c:RegisterEffect(e1)
	--cannot be target
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(aux.TargetBoolFunction(Card.IsCode,43990868))
	e2:SetValue(1)
	c:RegisterEffect(e2)
	--
	local e3=Effect.CreateEffect(c)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e3:SetDescription(aux.Stringid(43990871,1))
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW+CATEGORY_TODECK+CATEGORY_HANDES_OPPO)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,43990868)
	e3:SetCost(c43990871.slcost)
	e3:SetTarget(c43990871.sltg)
	e3:SetOperation(c43990871.slop)
	c:RegisterEffect(e3)
end
function c43990871.cfilter(c)
	return c:IsType(TYPE_RITUAL+TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ) and c:IsType(TYPE_MONSTER) and c:IsFaceupEx()
end
function c43990871.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(c43990871.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,nil)
	if chk==0 then return #g>0 and Duel.GetMZoneCount(tp)>0
		and Duel.IsPlayerCanSpecialSummonMonster(tp,43990868,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_WINDBEAST,ATTRIBUTE_WIND) end
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
function c43990871.spop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(c43990871.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,nil)
	if Duel.GetMZoneCount(tp)<=0 or #g==0 or not Duel.IsPlayerCanSpecialSummonMonster(tp,43990868,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_WINDBEAST,ATTRIBUTE_WIND) then return end
	local ft=Duel.IsPlayerAffectedByEffect(tp,59822133) and 1 or math.min(Duel.GetMZoneCount(tp),4)
	local t={}
	local ct=1
	for _,ty in pairs({ TYPE_RITUAL,TYPE_FUSION,TYPE_SYNCHRO,TYPE_XYZ }) do
		if g:IsExists(Card.IsType,1,nil,ty) and ct<=ft then t[ct]=ct ct=ct+1 end
	end
	if ct==1 then return end
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(43990871,2))
	ct=Duel.AnnounceNumber(tp,table.unpack(t))
	for i=1,ct do
		local token=Duel.CreateToken(tp,43990868)
		Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
	end
	Duel.SpecialSummonComplete()
end
function c43990871.fselect(g,tp)
	if #g>=1 and Duel.IsExistingMatchingCard(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,g) then return true end
	if #g>=2 and Duel.IsPlayerCanDraw(tp,1) then return true end
	if #g>=3 and Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,g) then return true end
	if #g>=4 and Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0 then return true end
	if #g>=5 and true then return true end
	return false
end
function c43990871.slcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetReleaseGroup(tp):Filter(Card.IsCode,nil,43990868)
	if chk==0 then return g:CheckSubGroup(c43990871.fselect) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local sg=g:SelectSubGroup(tp,c43990871.fselect,false,1,g:GetCount(),tp)
	aux.UseExtraReleaseCount(sg,tp)
	local ct=Duel.Release(sg,REASON_COST)
	e:SetLabel(ct)
end
function c43990871.sltg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsCostChecked() end
end
function c43990871.slop(e,tp,eg,ep,ev,re,r,rp)
	local ct=e:GetLabel()
	if ct>=1 then
		local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local dg=g:Select(tp,1,1,nil)
		Duel.HintSelection(dg)
		Duel.Destroy(dg,REASON_EFFECT)
	end
	if ct>=2 then
		Duel.BreakEffect()
		Duel.Draw(tp,1,REASON_EFFECT)
	end
	if ct>=3 then
		Duel.BreakEffect()
		local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local tg=g:Select(tp,1,1,nil)
		Duel.HintSelection(tg)
		Duel.SendtoDeck(tg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
	if ct>=4 then
		Duel.BreakEffect()
		local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
		local sg=g:RandomSelect(tp,1)
		Duel.SendtoGrave(sg,REASON_EFFECT+REASON_DISCARD)
	end
	if ct>=5 then
		Duel.BreakEffect()
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EFFECT_SKIP_TURN)
		e1:SetTargetRange(0,1)
		local rct=1
		if Duel.GetTurnPlayer()==1-tp then rct=2 end
		e1:SetReset(RESET_PHASE+PHASE_END+RESET_OPPO_TURN,rct)
		Duel.RegisterEffect(e1,tp)
	end
end
