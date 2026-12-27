-- 繁时·源起
local cm,m,o=GetID()

-- 战斗语音：台词登记在本体 60013085 的 str8~str15
function cm.battlevoice()
	Duel.Hint(24,0,aux.Stringid(60013085,math.random(7,14)))
end
function cm.initial_effect(c)
	-- 卡名记述：「露西亚·逆冕」
	aux.AddCodeList(c,60013085)

	-- 自己把「诸光尽默之渊」发动过的回合，从手卡发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e0:SetCondition(cm.handcon)
	c:RegisterEffect(e0)

	-- ①：作为发动时的效果处理
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(cm.tg1)
	e1:SetOperation(cm.op1)
	c:RegisterEffect(e1)

	-- ②：不能成为融合·同调·超量·连接召唤的素材，不能直接攻击
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(cm.luxiafil2)
	e2:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
	c:RegisterEffect(e3)
	local e4=e2:Clone()
	e4:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
	c:RegisterEffect(e4)
	local e5=e2:Clone()
	e5:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
	c:RegisterEffect(e5)
	local e6=e2:Clone()
	e6:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
	c:RegisterEffect(e6)

	-- ③：被效果破坏的场合才能发动（不能对应这个效果把陷阱卡的效果发动）
	local e7=Effect.CreateEffect(c)
	e7:SetDescription(aux.Stringid(m,3))
	e7:SetCategory(CATEGORY_TOHAND+CATEGORY_DRAW)
	e7:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e7:SetCode(EVENT_DESTROYED)
	e7:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e7:SetCountLimit(1,m)
	e7:SetCondition(cm.descon)
	e7:SetTarget(cm.tg3)
	e7:SetOperation(cm.op3)
	c:RegisterEffect(e7)
end

function cm.luxiafil(c)
	return c:IsCode(60013085)
end
-- FIELD 持续效果 SetTarget 回调签名 (e,c)
function cm.luxiafil2(e,c)
	return c:IsCode(60013085)
end
function cm.luxiamention(c)
	return aux.IsCodeListed(c,60013085)
end
function cm.handcon(e)
	local tp=e:GetHandlerPlayer()
	return Duel.GetFlagEffect(tp,60013094)>0
end
function cm.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function cm.op1(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)==0 then return end
	Duel.ConfirmDecktop(tp,4)
	local g=Duel.GetDecktopGroup(tp,4)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	Duel.DisableShuffleCheck()
	Duel.SendtoHand(tc,nil,REASON_EFFECT)
	Duel.ConfirmCards(1-tp,tc)
	g:RemoveCard(tc)
	if g:GetCount()>0 then Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_EFFECT) end
	if tc:IsLocation(LOCATION_HAND) and cm.luxiamention(tc) then
		local hg=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
		if hg:GetCount()>0 and Duel.SelectEffectYesNo(tp,e:GetHandler()) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
			local back=hg:Select(tp,1,1,nil)
			Duel.SendtoDeck(back,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
		end
		-- 这个回合，以下适用：自己把速攻魔法卡或是陷阱卡从手卡发动时
		local ne=Effect.CreateEffect(e:GetHandler())
		ne:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ne:SetCode(EVENT_CHAINING)
		ne:SetReset(RESET_PHASE+PHASE_END)
		ne:SetOperation(cm.chop)
		Duel.RegisterEffect(ne,tp)
	end
	cm.battlevoice()
end
function cm.chop(e,tp,eg,ep,ev,re,r,rp)
	if not re then return end
	local rc=re:GetHandler()
	if ep~=tp or not rc or not rc:IsPreviousLocation(LOCATION_HAND) then return end
	if not (re:IsActiveType(TYPE_QUICKPLAY) or re:IsActiveType(TYPE_TRAP)) then return end
	Duel.SetChainLimit(cm.chlimOpp)
	if cm.luxiamention(rc) then Duel.Draw(tp,1,REASON_EFFECT) end
end
function cm.chlimOpp(e,erp,etp)
	return erp==etp
end

function cm.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_EFFECT) and c:IsPreviousLocation(LOCATION_SZONE)
end
function cm.chlimTrap(te,rp,tp)
	local tc=te:GetHandler()
	return not (tc and tc:IsType(TYPE_TRAP))
end
function cm.gyfil(c)
	return cm.luxiamention(c) and c:IsAbleToHand()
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
		if cm.emptyfield(tp) and Duel.IsExistingMatchingCard(cm.gyfil,tp,LOCATION_GRAVE,0,1,nil)
			and Duel.SelectEffectYesNo(tp,c) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
			local g=Duel.SelectMatchingCard(tp,cm.gyfil,tp,LOCATION_GRAVE,0,1,1,nil)
			if g:GetCount()>0 then
				Duel.SendtoHand(g,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,g)
			end
		end
	end
	cm.battlevoice()
end
