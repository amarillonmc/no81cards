--方舟骑士团·书写规则
local cm,m=GetID()
cm.named_with_Arknight=1
cm.chain_list={}
function cm.initial_effect(c)
	--有「无根之人的故国」卡名记述
	aux.AddCodeList(c,29014311)
	--自己场上有「无根之人的故国」或恶魔族「方舟骑士团」超量怪兽的场合，这张卡在盖放的回合也能发动
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(m,0))
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e0:SetCondition(cm.actcon)
	c:RegisterEffect(e0)
	--①：自己场上有恶魔族「方舟骑士团」怪兽存在，连锁2以后才能发动
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,1))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCountLimit(1,m+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(cm.con)
	e1:SetTarget(cm.tg)
	e1:SetOperation(cm.op)
	c:RegisterEffect(e1)
end
--「方舟骑士团」卡
function cm.arknight(c)
	return c:IsSetCard(0x87af) or (_G["c"..c:GetCode()] and _G["c"..c:GetCode()].named_with_Arknight)
end
--「无根之人的故国」
function cm.envfilter(c)
	return c:IsCode(29014311)
end
--恶魔族「方舟骑士团」怪兽
function cm.mfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_FIEND) and cm.arknight(c)
end
--恶魔族「方舟骑士团」超量怪兽
function cm.xyzfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and cm.mfilter(c)
end
--盖放的回合也能发动
function cm.actcon(e)
	local tp=e:GetHandlerPlayer()
	return Duel.IsExistingMatchingCard(cm.envfilter,tp,LOCATION_FZONE,0,1,nil)
		or Duel.IsExistingMatchingCard(cm.xyzfilter,tp,LOCATION_MZONE,0,1,nil)
end
--①
function cm.con(e,tp,eg,ep,ev,re,r,rp)
	local ch=Duel.GetCurrentChain()
	if ch<1 then return false end
	if not Duel.IsExistingMatchingCard(cm.mfilter,tp,LOCATION_MZONE,0,1,nil) then return false end
	--连锁上至少要有一个由对方发动的效果
	for i=1,ch do
		if Duel.GetChainInfo(i,CHAININFO_TRIGGERING_PLAYER)==1-tp then
			return true
		end
	end
	return false
end
function cm.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	--记录这张卡发动时已经积累的连锁上由对方发动的效果
	local list={}
	for i=1,Duel.GetCurrentChain() do
		local te,p=Duel.GetChainInfo(i,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER)
		if te and p==1-tp then
			list[#list+1]=te
		end
	end
	cm.chain_list[tp]=list
end
function cm.op(e,tp,eg,ep,ev,re,r,rp)
	local list=cm.chain_list[tp]
	if not list or #list==0 then return end
	--这个回合，自己场上的卡不受那些效果影响
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetTargetRange(LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,0)
	e1:SetValue(function(e2,re2) return cm.ineff(list,re2) end)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function cm.ineff(list,re)
	if not re then return false end
	--同一个效果
	local rh=re:GetHandler()
	for i=1,#list do
		local te=list[i]
		if re==te then return true end
		--该效果处理中派生出来的效果（例如持续到回合结束的攻守变化）也算
		local th=te:GetHandler()
		if rh and th and rh==th then return true end
	end
	return false
end
