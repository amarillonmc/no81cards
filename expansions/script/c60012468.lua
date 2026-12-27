--毁灭怪腕
local cm,m,o=GetID()
function cm.initial_effect(c)
	--① 无效怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(cm.distg)
	e1:SetOperation(cm.disop)
	c:RegisterEffect(e1)
	--② 手卡公开检索
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1)
	e2:SetCondition(cm.pubcon)
	e2:SetTarget(cm.thtg)
	e2:SetOperation(cm.thop)
	c:RegisterEffect(e2)
end
function cm.cfilter(c)
	return c:GetCounter(0x62d)>0
end
function cm.disfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and not c:IsDisabled()
end
function cm.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(cm.disfilter,tp,0,LOCATION_MZONE,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,nil,1,1-tp,LOCATION_MZONE)
end
function cm.disable(c,e,tp)
	local ae=Effect.CreateEffect(e:GetHandler())
	ae:SetType(EFFECT_TYPE_SINGLE)
	ae:SetCode(EFFECT_DISABLE)
	ae:SetReset(RESET_PHASE+PHASE_END)
	c:RegisterEffect(ae)
	local ae2=Effect.CreateEffect(e:GetHandler())
	ae2:SetType(EFFECT_TYPE_SINGLE)
	ae2:SetCode(EFFECT_DISABLE_EFFECT)
	ae2:SetReset(RESET_PHASE+PHASE_END)
	c:RegisterEffect(ae2)
end
function cm.disop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)
	local tc=Duel.SelectMatchingCard(tp,cm.disfilter,tp,0,LOCATION_MZONE,1,1,nil):GetFirst()
	if not tc then return end
	cm.disable(tc,e,tp)
	local loc=LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE
	local cg=Duel.GetMatchingGroup(cm.cfilter,tp,loc,0,nil)
	local ct=0
	for c in aux.Next(cg) do ct=ct+c:GetCounter(0x62d) end
	if ct>=2 and Duel.IsExistingMatchingCard(cm.disfilter,tp,0,LOCATION_MZONE,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(m,2)) then
		local rem=0
		for i=1,2 do
			local g=Duel.GetMatchingGroup(cm.cfilter,tp,loc,0,nil)
			if #g==0 then break end
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
			local rc=g:Select(tp,1,1,nil):GetFirst()
			if rc and rc:RemoveCounter(tp,0x62d,1,REASON_EFFECT)>0 then rem=rem+1 end
		end
		if rem>=2 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)
			local g2=Duel.SelectMatchingCard(tp,cm.disfilter,tp,0,LOCATION_MZONE,1,1,nil)
			if #g2>0 then cm.disable(g2:GetFirst(),e,tp) end
		end
	end
end
function cm.pubcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPublic()
end
function cm.thfilter(c)
	return c:IsCode(60012387) and c:IsAbleToHand()
end
function cm.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)
end
function cm.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
