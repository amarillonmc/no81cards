--表里侦探·诺·莱芙
local cm,m,o=GetID()
local F_CNT=60012394+10000000
function cm.initial_effect(c)
	c:EnableCounterPermit(0x624,LOCATION_ONFIELD+LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED)
	--hand
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(cm.evcon)
	e1:SetTarget(cm.tdtg)
	e1:SetOperation(cm.tdop)
	c:RegisterEffect(e1)
	--summon
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetTarget(cm.sptg)
	e2:SetOperation(cm.spop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	--up
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCode(EFFECT_UPDATE_ATTACK)
	e4:SetCondition(cm.upcon)
	e4:SetValue(800)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e5)
	local e6=e4:Clone()
	e6:SetValue(cm.upval)
	c:RegisterEffect(e6)
	local e7=e6:Clone()
	e7:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e7)
end
function cm.evcon(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	return rc and rc:IsControler(tp)
		and rc:IsOnField() and rc:IsSetCard(0xc624)
		and not re:IsHasType(EFFECT_TYPE_ACTIVATE)
end
function cm.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
function cm.tdop(e,tp,eg,ep,ev,re,r,rp)
	local op=Duel.SelectOption(tp,aux.Stringid(m,2),aux.Stringid(m,3))
	if op==0 then
		Duel.ConfirmDecktop(tp,3)
		if Duel.GetDecktopGroup(tp,3):GetCount()>0 then Duel.SortDecktop(tp,tp,3) end
	else
		Duel.ShuffleDeck(tp)
	end
	local g=Duel.GetMatchingGroup(cm.canctr,tp,LOCATION_MZONE,0,nil)
	if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(m,4)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_COUNTER)
		local tc=g:Select(tp,1,1,nil):GetFirst()
		if tc then tc:AddCounter(0x624,1) Duel.RegisterFlagEffect(tp,60002148,0,0,1) end
	end
	Duel.RegisterFlagEffect(tp,F_CNT,0,0,1)
end
function cm.canctr(c)
	return c:IsFaceup() and c:IsCanAddCounter(0x624,1)
end
function cm.spfilter(c,e,tp)
	return c:IsCode(60012394) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function cm.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(cm.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function cm.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=Duel.SelectMatchingCard(tp,cm.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
	if not tc then return end
	Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	local t1=Duel.SelectOption(tp,aux.Stringid(m,5),aux.Stringid(m,6),aux.Stringid(m,7),aux.Stringid(m,8))
	cm.gain(e:GetHandler(),t1)
	local t2=Duel.SelectOption(tp,aux.Stringid(m,5),aux.Stringid(m,6),aux.Stringid(m,7),aux.Stringid(m,8))
	cm.gain(tc,t2)
	local ae=Effect.CreateEffect(tc)
	ae:SetType(EFFECT_TYPE_SINGLE)
	ae:SetCode(EFFECT_CHANGE_ATTRIBUTE)
	ae:SetValue(ATTRIBUTE_DARK)
	tc:RegisterEffect(ae)
	local ne=Effect.CreateEffect(tc)
	ne:SetType(EFFECT_TYPE_SINGLE)
	ne:SetCode(EFFECT_CANNOT_ACTIVATE)
	ne:SetValue(function(re) return re:GetHandler()==tc end)
	tc:RegisterEffect(ne)
end
function cm.gain(ec,op)
	if not ec or not ec:IsFaceup() then return end
	if op==0 then
		local e1=Effect.CreateEffect(ec)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		ec:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
		ec:RegisterEffect(e2)
	elseif op==1 then
		local e1=Effect.CreateEffect(ec)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DIRECT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		ec:RegisterEffect(e1)
	elseif op==2 then
		ec:RegisterFlagEffect(60012394,RESET_EVENT+RESETS_STANDARD,0,1)
		local qe=Effect.CreateEffect(ec)
		qe:SetType(EFFECT_TYPE_FIELD)
		qe:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		qe:SetCode(60012324)
		qe:SetTargetRange(1,0)
		qe:SetReset(RESET_EVENT+RESETS_STANDARD)
		ec:RegisterEffect(qe)
	else
		local e1=Effect.CreateEffect(ec)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(0,1)
		e1:SetTarget(function(e,c,sump,sumtype,sumpos,targetp)
			return bit.band(sumtype,SUMMON_TYPE_LINK)==SUMMON_TYPE_LINK
		end)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		ec:RegisterEffect(e1)
	end
end
function cm.upcon(e)
	return e:GetHandler():GetCounter(0x624)>0
end
function cm.upval(e,c)
	return Duel.GetFlagEffect(e:GetHandlerPlayer(),F_CNT)*400
end
