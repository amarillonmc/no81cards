-- 寒棘环生
local cm,m,o=GetID()

-- 战斗语音：台词登记在本体 60013085 的 str8~str15
function cm.battlevoice()
	Duel.Hint(24,0,aux.Stringid(60013085,math.random(7,14)))
end
function cm.initial_effect(c)
	-- 卡名记述：「露西亚·逆冕」（仿露西亚·深红囚影：只登记主卡号）
	aux.AddCodeList(c,60013085)

	-- 加入手卡的对方回合也能从手卡发动（仿 60000037 无我荒途：EVENT_TO_HAND 注册 flag）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e0:SetCode(EVENT_TO_HAND)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetOperation(cm.op0)
	c:RegisterEffect(e0)
	local eh=Effect.CreateEffect(c)
	eh:SetDescription(aux.Stringid(m,7))
	eh:SetType(EFFECT_TYPE_SINGLE)
	eh:SetCode(EFFECT_QP_ACT_IN_NTPHAND)
	eh:SetCondition(cm.handcon)
	c:RegisterEffect(eh)

	-- ①
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_RECOVER)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(cm.tg1)
	e1:SetOperation(cm.op1)
	c:RegisterEffect(e1)

	-- ②：抽卡以外的方式加入手卡时必发
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,2))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_SINGLE)
	e2:SetCode(EVENT_TO_HAND)
	e2:SetRange(LOCATION_HAND)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetCondition(cm.con2)
	e2:SetTarget(cm.tg2)
	e2:SetOperation(cm.op2)
	c:RegisterEffect(e2)
end

-- 加入手卡时记录「这个回合加入手卡」
function cm.op0(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():GetFieldID()<=172 then return end
	e:GetHandler():RegisterFlagEffect(m,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
function cm.handcon(e)
	return e:GetHandler():GetFlagEffect(m)~=0
end
function cm.luxiafil(c)
	return c:IsCode(60013085)
end
function cm.deckfil(c)
	return cm.luxiafil(c) and c:IsAbleToHand()
end
function cm.posfil(c)
	return cm.luxiafil(c) and c:IsFaceup() and c:IsPosition(POS_FACEUP_ATTACK) and c:IsCanChangePosition()
end
function cm.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(cm.deckfil,tp,LOCATION_DECK,0,1,nil)
			or Duel.IsExistingMatchingCard(cm.posfil,tp,LOCATION_MZONE,0,1,nil)
	end
end
function cm.op1(e,tp,eg,ep,ev,re,r,rp)
	local b1=Duel.IsExistingMatchingCard(cm.deckfil,tp,LOCATION_DECK,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(cm.posfil,tp,LOCATION_MZONE,0,1,nil)
	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(tp,aux.Stringid(m,3),aux.Stringid(m,4))
	elseif b2 then
		op=1
	end
	if op==0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,cm.deckfil,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
		local g=Duel.SelectMatchingCard(tp,cm.posfil,tp,LOCATION_MZONE,0,1,1,nil)
		if g:GetCount()>0 and Duel.ChangePosition(g,POS_FACEUP_DEFENSE)>0 then
			Duel.Recover(tp,1000,REASON_EFFECT)
		end
	end
	cm.battlevoice()
end

function cm.con2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return not c:IsReason(REASON_DRAW)
end
function cm.fieldfil(c)
	return true
end
function cm.chlimPublic(te,rp,tp)
	local tc=te:GetHandler()
	return not (tc and tc:IsPublic())
end
function cm.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local loc=LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE
	if chk==0 then
		return Duel.IsExistingMatchingCard(cm.fieldfil,tp,loc,0,1,nil)
			and Duel.IsExistingMatchingCard(cm.fieldfil,tp,0,loc,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,0,loc)
	Duel.SetChainLimit(cm.chlimPublic)
end
function cm.op2(e,tp,eg,ep,ev,re,r,rp)
	local loc=LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE
	local g1=Duel.GetMatchingGroup(cm.fieldfil,tp,loc,0,nil)
	if g1:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g2=Duel.SelectMatchingCard(tp,cm.fieldfil,tp,0,loc,1,1,nil)
	if g2:GetCount()==0 then return end
	Duel.Destroy(g1+g2,REASON_EFFECT)
	cm.battlevoice()
end
