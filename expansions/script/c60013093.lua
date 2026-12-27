-- 暮途归斩
local cm,m,o=GetID()

-- 战斗语音：台词登记在本体 60013085 的 str8~str15
function cm.battlevoice()
	Duel.Hint(24,0,aux.Stringid(60013085,math.random(7,14)))
end
function cm.initial_effect(c)
	-- 卡名记述：「露西亚·逆冕」（仿露西亚·深红囚影：只登记主卡号）
	aux.AddCodeList(c,60013085)

	-- 对方回合且有「露西亚·逆冕」时从手卡发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_QP_ACT_IN_NTPHAND)
	e0:SetCondition(cm.handcon)
	c:RegisterEffect(e0)

	-- ①：这个卡名的卡的①的效果1回合只能使用1次
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,m)
	e1:SetTarget(cm.tg1)
	e1:SetOperation(cm.op1)
	c:RegisterEffect(e1)

	-- ②：残渊哀鸣/寒棘环生被送去自己墓地时必发
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,2))
	e2:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_SINGLE)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetCondition(cm.con2)
	e2:SetTarget(cm.tg2)
	e2:SetOperation(cm.op2)
	c:RegisterEffect(e2)
end

function cm.handcon(e)
	local tp=e:GetHandlerPlayer()
	return Duel.GetTurnPlayer()~=tp
		and Duel.IsExistingMatchingCard(cm.luxiafil,tp,LOCATION_MZONE,0,1,nil)
end
function cm.luxiafil(c)
	return c:IsCode(60013085)
end
function cm.gybase(c,tp)
	return c:IsAbleToHand() and c:GetTurnID()==Duel.GetTurnCount()
		and not c:IsReason(REASON_RETURN)
end
function cm.samecode(c,code)
	return c:GetCode()==code
end
function cm.gyfil(c,tp,sg)
	return cm.gybase(c,tp) and not sg:IsExists(cm.samecode,1,nil,c:GetCode())
end
function cm.gycheck(tp)
	local g=Duel.GetMatchingGroup(cm.gybase,tp,LOCATION_GRAVE,0,nil)
	local names={}
	local tc=g:GetFirst()
	while tc do
		names[tc:GetCode()]=true
		tc=g:GetNext()
	end
	local n=0
	for _ in pairs(names) do n=n+1 end
	return n>=2
end
function cm.luxiamention(c)
	return aux.IsCodeListed(c,60013085)
end
function cm.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return cm.gycheck(tp) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_GRAVE)
end
function cm.op1(e,tp,eg,ep,ev,re,r,rp)
	local sg=Group.CreateGroup()
	for i=1,2 do
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local tc=Duel.SelectMatchingCard(tp,cm.gyfil,tp,LOCATION_GRAVE,0,1,1,nil,sg):GetFirst()
		if not tc then return end
		sg:AddCard(tc)
	end
	Duel.SendtoHand(sg,nil,REASON_EFFECT)
	Duel.ConfirmCards(1-tp,sg)
	if not sg:IsExists(cm.luxiamention,1,nil) then Duel.SetLP(tp,1) end
	cm.battlevoice()
end

function cm.is9192(c,tp)
	return c:IsCode(60013091,60013092) and c:IsPreviousControler(tp)
end
function cm.con2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not eg or not eg:IsExists(cm.is9192,1,nil,tp) then return false end
	if c:IsLocation(LOCATION_HAND) then return c:IsPublic() end
	return c:IsLocation(LOCATION_GRAVE)
end
function cm.chlimGY(te,rp,tp)
	local tc=te:GetHandler()
	return not (tc and tc:IsLocation(LOCATION_GRAVE))
end
function cm.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetChainLimit(cm.chlimGY)
end
function cm.retfil(c)
	return c:IsCode(60013091,60013092) and c:IsAbleToHand()
end
function cm.op2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsLocation(LOCATION_HAND) then
		Duel.SendtoGrave(c,REASON_EFFECT)
	elseif c:IsLocation(LOCATION_GRAVE) then
		Duel.SendtoDeck(c,tp,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
	local op=1
	if Duel.IsExistingMatchingCard(cm.retfil,tp,LOCATION_GRAVE,0,1,nil) then
		op=Duel.SelectOption(tp,aux.Stringid(m,3),aux.Stringid(m,4))
	end
	if op==0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,cm.retfil,tp,LOCATION_GRAVE,0,1,1,nil)
		if g:GetCount()>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	else
		Duel.Draw(tp,1,REASON_EFFECT)
		Duel.Damage(tp,800,REASON_EFFECT)
	end
	cm.battlevoice()
end
