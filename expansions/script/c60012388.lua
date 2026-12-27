--理想国·涅格尔赫亚
local cm,m,o=GetID()
function cm.initial_effect(c)
	c:EnableCounterPermit(0x62d,LOCATION_ONFIELD)
	--activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetOperation(cm.actop)
	c:RegisterEffect(e0)
	--destroy
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_ADJUST)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCondition(cm.descon)
	e1:SetOperation(cm.desop)
	c:RegisterEffect(e1)
	--public
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,0))
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(cm.pubcon)
	e2:SetTarget(cm.pubtg)
	e2:SetOperation(cm.pubop)
	c:RegisterEffect(e2)
	--quick
	local e3q=e2:Clone()
	e3q:SetType(EFFECT_TYPE_QUICK_O)
	e3q:SetCondition(cm.pubcon_q)
	c:RegisterEffect(e3q)
	--remove
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(m,1))
	e3:SetCategory(CATEGORY_RECOVER+CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetCode(EVENT_REMOVE)
	e3:SetCondition(cm.rmcon_hf)
	e3:SetTarget(cm.rmtg)
	e3:SetOperation(cm.rmop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCountLimit(1,m)
	e4:SetCondition(cm.rmcon_other)
	c:RegisterEffect(e4)
end
function cm.evfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xc624) and c:IsAbleToRemove()
end
function cm.actop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	c:AddCounter(0x62d,1)
	local g=Duel.GetMatchingGroup(cm.evfilter,tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,0,c)
	if #g==0 then return end
	local ct=0
	for tc in aux.Next(g) do ct=ct+tc:GetCounter(0x62d) end
	Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	if ct>0 then c:AddCounter(0x62d,ct) end
end
function cm.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsFaceup() and c:GetCounter(0x62d)==0
end
function cm.desop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Destroy(e:GetHandler(),REASON_RULE)
end
function cm.npub(c)
	return not c:IsPublic()
end
function cm.pubgroup(tp)
	local hg=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
	if #hg==0 then return nil end
	local ng=hg:Filter(cm.npub,nil)
	if #ng==0 then return nil end
	return ng
end
function cm.publiccard(tp,tc)
	Duel.ConfirmCards(tp,tc)
	local pe=Effect.CreateEffect(tc)
	pe:SetType(EFFECT_TYPE_SINGLE)
	pe:SetCode(EFFECT_PUBLIC)
	pe:SetProperty(EFFECT_FLAG_CLIENT_HINT)
	pe:SetDescription(aux.Stringid(m,0))
	pe:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(pe)
	Duel.ShuffleHand(1-tp)
end
function cm.pubcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetCounter(0x62d)>0
end
function cm.pubcon_q(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetCounter(0x62d)>0
		and Duel.IsPlayerAffectedByEffect(tp,60012324)
end
function cm.pubtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local c=e:GetHandler()
		if c:GetCounter(0x62d)<=0 then return false end
		return cm.pubgroup(tp)~=nil or Duel.IsPlayerCanDraw(tp,1)
	end
	if cm.pubgroup(tp)==nil then Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1) end
end
function cm.pubop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:GetCounter(0x62d)<=0 then return end
	local ng=cm.pubgroup(tp)
	if ng then
		local tc=ng:RandomSelect(tp,1):GetFirst()
		if tc then cm.publiccard(tp,tc) end
	else
		Duel.Draw(tp,1,REASON_EFFECT)
	end
	if c:GetCounter(0x62d)>0 then c:RemoveCounter(tp,0x62d,1,REASON_EFFECT) end
end
function cm.from_hf(e)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_HAND+LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE)
end
function cm.rmcon_hf(e,tp,eg,ep,ev,re,r,rp)
	return cm.from_hf(e)
end
function cm.rmcon_other(e,tp,eg,ep,ev,re,r,rp)
	return not cm.from_hf(e)
end
function cm.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if cm.pubgroup(tp)==nil then return Duel.IsPlayerCanDraw(tp,1) end
		return true
	end
	if cm.pubgroup(tp)==nil then
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	else
		Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,1000)
	end
end
function cm.rmop(e,tp,eg,ep,ev,re,r,rp)
	if cm.pubgroup(tp)==nil then
		Duel.Draw(tp,1,REASON_EFFECT)
	else
		Duel.Recover(tp,1000,REASON_EFFECT)
	end
end
