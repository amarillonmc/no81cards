-- 时序遍历
local cm,m,o=GetID()

-- 战斗语音：台词登记在本体 60013085 的 str8~str15
function cm.battlevoice()
	Duel.Hint(24,0,aux.Stringid(60013085,math.random(7,14)))
end
function cm.initial_effect(c)
	-- 卡名记述：「露西亚·逆冕」
	aux.AddCodeList(c,60013085)

	-- 加入手卡的回合从手卡发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e0:SetCode(EVENT_TO_HAND)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetOperation(cm.op0)
	c:RegisterEffect(e0)
	local eh=Effect.CreateEffect(c)
	eh:SetDescription(aux.Stringid(m,5))
	eh:SetType(EFFECT_TYPE_SINGLE)
	eh:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	eh:SetCondition(cm.handcon)
	c:RegisterEffect(eh)

	-- ①：作为发动时的效果处理
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(cm.tg1)
	e1:SetOperation(cm.op1)
	c:RegisterEffect(e1)

	-- ②：攻守+3000、不能直接攻击
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(cm.luxiafil2)
	e2:SetValue(3000)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e3)
	local e4=e2:Clone()
	e4:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
	e4:SetValue(1)
	c:RegisterEffect(e4)

	-- ③：被效果破坏的场合才能发动（不能对应这个效果把陷阱卡的效果发动）
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(m,3))
	e5:SetCategory(CATEGORY_TOHAND+CATEGORY_DRAW)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_DESTROYED)
	e5:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e5:SetCountLimit(1,m)
	e5:SetCondition(cm.descon)
	e5:SetTarget(cm.tg3)
	e5:SetOperation(cm.op3)
	c:RegisterEffect(e5)
end

function cm.op0(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():GetFieldID()<=172 then return end
	e:GetHandler():RegisterFlagEffect(m,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
function cm.handcon(e)
	local c=e:GetHandler()
	-- 加入手卡的回合（含决斗开始的初始手卡：先攻第1回合/后攻第2回合）
	return c:GetFlagEffect(m)~=0 or (c:GetFieldID()<=172 and Duel.GetTurnCount()<=2)
end
function cm.luxiafil(c)
	return c:IsCode(60013085)
end
-- FIELD 持续效果 SetTarget 回调签名 (e,c)
function cm.luxiafil2(e,c)
	return c:IsCode(60013085)
end
function cm.spfil(c)
	return aux.IsCodeListed(c,60013085) and c:IsType(TYPE_QUICKPLAY) and c:IsAbleToHand()
end
function cm.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(cm.spfil,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,800)
end
function cm.op1(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,cm.spfil,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()==0 then return end
	Duel.SendtoHand(g,nil,REASON_EFFECT)
	Duel.ConfirmCards(1-tp,g)
	local tc=g:GetFirst()
	if tc:IsLocation(LOCATION_HAND) and Duel.SelectEffectYesNo(tp,e:GetHandler()) then
		local te=tc:GetActivateEffect()
		if te then
			local op=te:GetOperation()
			if op then op(te,tp,eg,ep,ev,re,r,rp) end
		end
	end
	Duel.Damage(tp,800,REASON_EFFECT)
	cm.battlevoice()
end

function cm.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_EFFECT) and c:IsPreviousLocation(LOCATION_SZONE)
end
function cm.chlimTrap(te,rp,tp)
	local tc=te:GetHandler()
	return not (tc and tc:IsType(TYPE_TRAP))
end
function cm.tg3(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
	Duel.SetChainLimit(cm.chlimTrap)
end
function cm.emptyfield(tp)
	return Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,0)==0
end
function cm.op3(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SendtoHand(c,nil,REASON_EFFECT)>0 then
		if cm.emptyfield(tp) and Duel.IsPlayerCanDraw(tp,1) then
			Duel.Draw(tp,1,REASON_EFFECT)
		end
	end
	cm.battlevoice()
end
