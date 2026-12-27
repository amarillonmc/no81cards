-- 诸光尽默之渊
local cm,m,o=GetID()
local F_TRIG=m+10000000
local F_NEG=m+20000000

-- 必杀语音：台词登记在本卡 str5~str7
function cm.ultvoice()
	Duel.Hint(24,0,aux.Stringid(60013094,math.random(4,6)))
end

-- 诱发类效果变必发：仿「游梦华」，在效果登记时按flag复制TRIGGER_O为TRIGGER_F
if not cm.trighook then
	cm.trighook=true
	cm._registereffect=Card.RegisterEffect
	Card.RegisterEffect=function(card,eff)
		cm._registereffect(card,eff)
		if eff:IsHasType(EFFECT_TYPE_TRIGGER_O) then
			local neff=eff:Clone()
			neff:SetType(eff:GetType()-EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_TRIGGER_F)
			if eff:GetCondition()~=nil then
				neff:SetCondition(cm.ncon)
			else
				neff:SetCondition(cm.ncon2)
			end
			if eff:GetTarget()~=nil then neff:SetTarget(cm.ntg) end
			card:RegisterEffect(neff)
			cm[neff]=eff
		end
	end
end

function cm.initial_effect(c)
	-- 卡名记述：「露西亚·逆冕」（仿露西亚·深红囚影：只登记主卡号）
	aux.AddCodeList(c,60013085)

	-- 自己场上有「露西亚·逆冕」时从手卡发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e0:SetCondition(cm.handcon)
	c:RegisterEffect(e0)

	-- ①：诱发类效果以外的效果发动时才能发动
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(cm.actcon)
	e1:SetOperation(cm.actop)
	c:RegisterEffect(e1)

	-- 记录这个回合开始时的基本分，仿「百态妄相」
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_PREDRAW)
	e3:SetCountLimit(1)
	e3:SetRange(0xff)
	e3:SetOperation(cm.retop)
	c:RegisterEffect(e3)

	-- ②
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,2))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetLabelObject(e3)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(cm.lptg)
	e2:SetOperation(cm.lpop)
	c:RegisterEffect(e2)
end

-- TRIGGER_O -> TRIGGER_F 的复制体
function cm.ncon(e,tp,eg,ep,ev,re,r,rp)
	local oc=cm[e]:GetCondition()
	return oc(e,tp,eg,ep,ev,re,r,rp) and Duel.GetFlagEffect(0,F_TRIG)~=0
end
function cm.ncon2(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetFlagEffect(0,F_TRIG)~=0
end
function cm.ntg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local otg=cm[e]:GetTarget()
	if chkc then return otg(e,tp,eg,ep,ev,re,r,rp,1,1) end
	if chk==0 then return true end
	otg(e,tp,eg,ep,ev,re,r,rp)
end

function cm.luxiafil(c)
	return c:IsCode(60013085)
end
function cm.handcon(e)
	local tp=e:GetHandlerPlayer()
	return Duel.IsExistingMatchingCard(cm.luxiafil,tp,LOCATION_MZONE,0,1,nil)
end
function cm.actcon(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	-- 已是「附加效果适用中」则不重复主动添加（flag 守卫）
	if Duel.GetFlagEffect(0,F_TRIG)>0 then return false end
	return bit.band(re:GetType(),EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_TRIGGER_F)==0
end
-- 禁止诱发类效果选发发动，配合 TRIGGER_F 复制体实现「必须发动」（仿游梦华）
function cm.aclimit(e,re,tp)
	return re and bit.band(re:GetType(),EFFECT_TYPE_TRIGGER_O)>0
end
function cm.actop(e,tp,eg,ep,ev,re,r,rp)
	-- 记录「本回合自己把「诸光尽默之渊」发动过」，供 60013099/60013100 手卡发动判定
	Duel.RegisterFlagEffect(tp,60013094,RESET_PHASE+PHASE_END,0,1)
	Duel.RegisterFlagEffect(0,F_TRIG,RESET_PHASE+PHASE_END,0,1)
	local na=Effect.CreateEffect(e:GetHandler())
	na:SetType(EFFECT_TYPE_FIELD)
	na:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	na:SetCode(EFFECT_CANNOT_ACTIVATE)
	na:SetTargetRange(1,1)
	na:SetValue(cm.aclimit)
	na:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(na,tp)
	local ne=Effect.CreateEffect(e:GetHandler())
	ne:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	ne:SetCode(EVENT_CHAINING)
	ne:SetOperation(cm.negop)
	ne:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(ne,tp)
	cm.ultvoice()
end
function cm.negop(e,tp,eg,ep,ev,re,r,rp)
	if not re or Duel.GetFlagEffect(0,F_NEG)>0 then return end
	if bit.band(re:GetType(),EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_TRIGGER_F)==0 then return end
	local rc=re:GetHandler()
	if not rc or not Duel.IsChainNegatable(ev) then return end
	if not Duel.SelectEffectYesNo(tp,e:GetHandler()) then return end
	Duel.Hint(HINT_CARD,0,m)
	if Duel.NegateEffect(ev) then
		Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)
		Duel.RegisterFlagEffect(0,F_NEG,RESET_PHASE+PHASE_END,0,1)
		e:Reset()
	end
end

function cm.retop(e,tp,eg,ep,ev,re,r,rp)
	e:SetLabel(Duel.GetLP(tp))
end
function cm.lptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLP(tp)~=e:GetLabelObject():GetLabel() end
end
function cm.lpop(e,tp,eg,ep,ev,re,r,rp)
	local label=e:GetLabelObject():GetLabel()
	if Duel.GetLP(tp)~=label then Duel.SetLP(tp,label) end
	cm.ultvoice()
end
