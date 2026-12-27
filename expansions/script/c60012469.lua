--次元异客
local cm,m,o=GetID()
function cm.initial_effect(c)
	c:EnableCounterPermit(0x624,LOCATION_ONFIELD+LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED)
	--连接召唤：从除外特招的怪兽1只
	aux.AddLinkProcedure(c,cm.lfilter,1,1)
	--① 连接召唤成功
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_DRAW+CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCondition(cm.spcon)
	e1:SetTarget(cm.sptg)
	e1:SetOperation(cm.spop)
	c:RegisterEffect(e1)
	--② 攻守上升
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetCondition(cm.upcon)
	e2:SetValue(800)
	c:RegisterEffect(e2)
	local e2d=e2:Clone()
	e2d:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e2d)
	--② 双方公开手卡
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(m,1))
	e3:SetCategory(CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCountLimit(1)
	e3:SetCondition(cm.upcon)
	e3:SetTarget(cm.pbtg)
	e3:SetOperation(cm.pbop)
	c:RegisterEffect(e3)
	--③ 除外区复活
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(m,2))
	e4:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_REMOVED)
	e4:SetCountLimit(1,m)
	e4:SetTarget(cm.rmtg)
	e4:SetOperation(cm.rmop)
	c:RegisterEffect(e4)
end
function cm.lfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsFaceup() and c:IsPreviousLocation(LOCATION_REMOVED)
end
function cm.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_LINK
end
function cm.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,0,1,nil)
		and Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function cm.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,0,1,1,nil)
	if #g>0 and Duel.Remove(g,POS_FACEUP,REASON_EFFECT)>0 then
		Duel.Draw(tp,1,REASON_EFFECT)
		if c:IsFaceup() and c:IsRelateToEffect(e) and c:IsCanAddCounter(0x624,1) then
			c:AddCounter(0x624,1)
			Duel.RegisterFlagEffect(tp,60002148,0,0,1)
		end
	end
end
function cm.upcon(e)
	return e:GetHandler():GetCounter(0x624)>0
end
function cm.pbtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return #Duel.GetFieldGroup(tp,LOCATION_HAND,0)>0
		and #Duel.GetFieldGroup(tp,0,LOCATION_HAND)>0 end
end
function cm.publiccard(tp,tc)
	Duel.ConfirmCards(1-tp,tc)
	local pe=Effect.CreateEffect(tc)
	pe:SetType(EFFECT_TYPE_SINGLE)
	pe:SetCode(EFFECT_PUBLIC)
	pe:SetProperty(EFFECT_FLAG_CLIENT_HINT)
	pe:SetDescription(aux.Stringid(m,3))
	pe:SetReset(RESET_PHASE+PHASE_END)
	tc:RegisterEffect(pe)
end
function cm.pbop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local hg=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
	local og=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
	if #hg==0 or #og==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local tc=hg:Select(tp,1,1,nil):GetFirst()
	local oc=og:RandomSelect(tp,1):GetFirst()
	if tc then cm.publiccard(tp,tc) end
	if oc then
		Duel.ConfirmCards(tp,oc)
		local pe=Effect.CreateEffect(oc)
		pe:SetType(EFFECT_TYPE_SINGLE)
		pe:SetCode(EFFECT_PUBLIC)
		pe:SetProperty(EFFECT_FLAG_CLIENT_HINT)
		pe:SetReset(RESET_PHASE+PHASE_END)
		oc:RegisterEffect(pe)
		Duel.ShuffleHand(1-tp)
	end
	local mon=nil
	if tc and tc:IsType(TYPE_MONSTER) then mon=tc
	elseif oc and oc:IsType(TYPE_MONSTER) then mon=oc end
	if mon then
		if c:IsFaceup() and c:IsRelateToEffect(e) then
			local ae=Effect.CreateEffect(c)
			ae:SetType(EFFECT_TYPE_SINGLE)
			ae:SetCode(EFFECT_UPDATE_ATTACK)
			ae:SetValue(mon:GetAttack())
			ae:SetReset(RESET_PHASE+PHASE_END)
			c:RegisterEffect(ae)
		end
	else
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
function cm.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_REMOVED,0,5,c)
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,5,tp,LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function cm.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_REMOVED,0,5,5,c)
	if #g>0 and Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 then
		if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
	end
end
