-- 冠棘之佑
local cm,m,o=GetID()

local F_ATK=m+30000000		-- ②已给该怪兽挂上贯穿/2倍伤害（怪兽flag，防重复）

-- 战斗语音：台词登记在本体 60013085 的 str8~str15
function cm.battlevoice()
	Duel.Hint(24,0,aux.Stringid(60013085,math.random(7,14)))
end
function cm.initial_effect(c)
	-- 卡名记述：「露西亚·逆冕」
	aux.AddCodeList(c,60013085)

	-- 自己场上有「露西亚·逆冕」时从手卡发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e0:SetCondition(cm.handcon)
	c:RegisterEffect(e0)

	-- ①：支付一半基本分
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(cm.cost1)
	e1:SetTarget(cm.tg1)
	e1:SetOperation(cm.op1)
	c:RegisterEffect(e1)

	-- ②：不能直接攻击（场地持续）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(cm.luxiafil2)
	e2:SetValue(1)
	c:RegisterEffect(e2)

	-- ②：给场上「露西亚·逆冕」挂贯穿+2倍伤害
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_ADJUST)
	e3:SetRange(LOCATION_SZONE)
	e3:SetOperation(cm.adjop)
	c:RegisterEffect(e3)

	-- ③：被效果破坏的场合才能发动（不能对应这个效果把永续魔法·陷阱卡的效果发动）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(m,3))
	e4:SetCategory(CATEGORY_TOHAND+CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_DESTROYED)
	e4:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetCountLimit(1,m)
	e4:SetCondition(cm.descon)
	e4:SetTarget(cm.tg3)
	e4:SetOperation(cm.op3)
	c:RegisterEffect(e4)
end

function cm.luxiafil(c)
	return c:IsCode(60013085)
end
-- FIELD 持续效果 SetTarget 回调签名 (e,c)
function cm.luxiafil2(e,c)
	return c:IsCode(60013085)
end
function cm.handcon(e)
	local tp=e:GetHandlerPlayer()
	return Duel.IsExistingMatchingCard(cm.luxiafil,tp,LOCATION_MZONE,0,1,nil)
end
function cm.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.PayLPCost(tp,math.floor(Duel.GetLP(tp)/2))
end
function cm.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,3) end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,tp,LOCATION_HAND)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,3)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE)
end
function cm.emptyfield(tp)
	return Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,0)==0
end
function cm.op1(e,tp,eg,ep,ev,re,r,rp)
	local hg=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
	if hg:GetCount()>0 then Duel.SendtoDeck(hg,nil,SEQ_DECKBOTTOM,REASON_EFFECT) end
	Duel.Draw(tp,3,REASON_EFFECT)
	local loc=LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE
	local g=Duel.GetFieldGroup(tp,loc,0)
	if g:GetCount()>0 then Duel.Destroy(g,REASON_EFFECT) end
	cm.battlevoice()
end

-- ② 持续给「露西亚·逆冕」挂效果
function cm.adjop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(cm.luxiafil,tp,LOCATION_MZONE,0,nil)
	local tc=g:GetFirst()
	while tc do
		if tc:GetFlagEffect(F_ATK)==0 then
			tc:RegisterFlagEffect(F_ATK,RESET_EVENT+RESETS_STANDARD,0,1)
			local p=Effect.CreateEffect(tc)
			p:SetType(EFFECT_TYPE_SINGLE)
			p:SetCode(EFFECT_PIERCE)
			p:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(p)
			local d=Effect.CreateEffect(tc)
			d:SetType(EFFECT_TYPE_SINGLE)
			d:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
			d:SetCondition(cm.damcon)
			d:SetValue(aux.ChangeBattleDamage(1,DOUBLE_DAMAGE))
			d:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(d)
		end
		tc=g:GetNext()
	end
end
function cm.damcon(e)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	return Duel.GetAttacker()==c and bc~=nil and bc:IsDefensePos()
end

function cm.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_EFFECT) and c:IsPreviousLocation(LOCATION_SZONE)
end
function cm.chlimCT(te,rp,tp)
	local tc=te:GetHandler()
	return not (tc and tc:IsType(TYPE_SPELL+TYPE_TRAP) and tc:IsType(TYPE_CONTINUOUS))
end
function cm.tg3(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
	Duel.SetChainLimit(cm.chlimCT)
end
function cm.op3(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SendtoHand(c,nil,REASON_EFFECT)>0 then
		local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,nil)
		if g:GetCount()>0 and Duel.SelectEffectYesNo(tp,c) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
			local dg=g:Select(tp,1,1,nil)
			if dg:GetCount()>0 then Duel.Destroy(dg,REASON_EFFECT) end
		end
	end
	cm.battlevoice()
end
