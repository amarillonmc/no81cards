--织巢之义 忠指护父 (33310464)
--包含「织巢」或「忠指」怪兽的怪兽2只
--这个卡名的①②的效果1回合各能使用1次。
--①：这张卡特殊召唤成功的场合才能发动。从卡组把1张「织巢」或「忠指」魔法·陷阱卡加入手卡。
--②：对方场上攻击力最高的怪兽的效果发动时或和自己场上的怪兽进行战斗的攻击宣言时才能发动。那个无效。那之后，可以把进行战斗的那2只怪兽全部破坏。
--③：已是被破坏的这张卡在墓地存在的场合，没有得到过以下效果的自己场上的「斩烬织巢之刃 良秀」得到以下效果。
--●这张卡进行战斗的场合，这张卡的攻击力上升500，自己受到的战斗伤害变成一半。
local s,id=GetID()

s.VHisc_WEAVENEST=true
s.VHisc_ZHONGZHI=true
local CARD_RYOSHU=33310451

s.listed_names={CARD_RYOSHU}

function s.initial_effect(c)
	--==================== 连接召唤手续 ====================
	c:EnableReviveLimit()
	aux.AddLinkProcedure(c,nil,2,99,s.lcheck)

	--==================== ①：特殊召唤成功时检索「织巢」/「忠指」魔法·陷阱 ====================
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)

	--==================== ②-1：对方场上攻击力最高的怪兽的效果发动时无效 ====================
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.discon)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)

	--==================== ②-2：和自己场上的怪兽进行战斗的攻击宣言时无效，之后可以全部破坏 ====================
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+1)
	e3:SetCondition(s.atkcon)
	e3:SetTarget(s.atktg)
	e3:SetOperation(s.atkop)
	c:RegisterEffect(e3)

	--==================== ③：给予「斩烬织巢之刃 良秀」战斗时攻击力上升500 ====================
	local ge1=Effect.CreateEffect(c)
	ge1:SetDescription(aux.Stringid(id,2))
	ge1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	ge1:SetCode(EVENT_BATTLE_START)
	ge1:SetCondition(s.batcon)
	ge1:SetOperation(s.batop)
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetTargetRange(LOCATION_MZONE,0)
	e4:SetCondition(s.grantcon)
	e4:SetTarget(s.granttg)
	e4:SetLabelObject(ge1)
	c:RegisterEffect(e4)

	--==================== ③：给予「斩烬织巢之刃 良秀」自己受到的战斗伤害减半 ====================
	local ge2=Effect.CreateEffect(c)
	ge2:SetDescription(aux.Stringid(id,2))
	ge2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	ge2:SetCode(EVENT_PRE_BATTLE_DAMAGE)
	ge2:SetCondition(s.damcon)
	ge2:SetOperation(s.damop)
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e5:SetRange(LOCATION_GRAVE)
	e5:SetTargetRange(LOCATION_MZONE,0)
	e5:SetCondition(s.grantcon)
	e5:SetTarget(s.granttg2)
	e5:SetLabelObject(ge2)
	c:RegisterEffect(e5)
end

--==================== 连接素材「织巢」或「忠指」怪兽 ====================
function s.matfilter(c)
	return c.VHisc_WEAVENEST or c.VHisc_ZHONGZHI
end

function s.lcheck(g,lc,sumtype,tp)
	return g:IsExists(s.matfilter,1,nil)
end

--==================== ① ====================
--「织巢」或「忠指」魔法·陷阱卡
function s.thfilter(c)
	return (c.VHisc_WEAVENEST or c.VHisc_ZHONGZHI) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

--==================== ②-1：效果发动无效 ====================
--用于判断是否为对方场上攻击力最高的怪兽
function s.highatkfilter(c,atk)
	return c:IsFaceup() and c:GetAttack()>atk
end

function s.discon(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not re:IsActiveType(TYPE_MONSTER) then return false end
	local rc=re:GetHandler()
	if not rc or not rc:IsFaceup() or not rc:IsControler(1-tp) or not rc:IsLocation(LOCATION_MZONE) then return false end
	if not Duel.IsChainNegatable(ev) then return false end
	--对方场上不存在攻击力比它更高的怪兽
	return not Duel.IsExistingMatchingCard(s.highatkfilter,tp,0,LOCATION_MZONE,1,nil,rc:GetAttack())
end

function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsChainNegatable(ev) end
	local rc=re:GetHandler()
	if rc then
		Duel.SetOperationInfo(0,CATEGORY_DISABLE,rc,1,0,0)
	end
end

function s.disop(e,tp,eg,ep,ev,re,r,rp)
	Duel.NegateActivation(ev)
end

--==================== ②-2：攻击宣言无效 ====================
--对方怪兽攻击自己场上怪兽的攻击宣言
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ac=Duel.GetAttacker()
	local tc=Duel.GetAttackTarget()
	if not ac:IsControler(1-tp) then ac,tc=tc,ac end
	return ac and ac:IsControler(1-tp) and ac:IsFaceup() and not Duel.IsExistingMatchingCard(s.highatkfilter,tp,0,LOCATION_MZONE,1,nil,ac:GetAttack())
end

function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	local a=Duel.GetAttacker()
	local d=Duel.GetAttackTarget()
	if chk==0 then return a~=nil and d~=nil end
	local g=Group.FromCards(a,d)
	Duel.SetTargetCard(g)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,2,0,0)
end

function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if Duel.NegateAttack()==0 then return end
	if not g then return end
	--那之后，可以把进行战斗的那2只怪兽全部破坏
	if Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		Duel.HintSelection(g)
		Duel.Destroy(g,REASON_EFFECT)
	end
end

--==================== ③：给予良秀效果 ====================
function s.grantcon(e)
	return e:GetHandler():IsReason(REASON_DESTROY)
end

function s.gravefilter(c)
	return c:IsCode(id) and c:IsReason(REASON_DESTROY) and not c:IsDisabled()
end

--判定良秀是否可以取得效果（多张同名卡被破坏时，只由最新一张授予）
function s.grantcheck(e,c)
	if not c:IsFaceup() or not c:IsCode(CARD_RYOSHU) then return false end
	local h=e:GetHandler()
	local g=Duel.GetMatchingGroup(s.gravefilter,h:GetControler(),LOCATION_GRAVE,0,nil)
	local tc=g:GetFirst()
	while tc do
		if tc~=h and tc:GetFieldID()<h:GetFieldID() then return false end
		tc=g:GetNext()
	end
	return true
end

--授予效果（仅此处登记提示标记，避免两条授予效果重复显示）
function s.granttg(e,c)
	if not s.grantcheck(e,c) then return false end
	c:RegisterFlagEffect(CARD_RYOSHU,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,2))
	return true
end

function s.granttg2(e,c)
	return s.grantcheck(e,c)
end

function s.batcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c==Duel.GetAttacker() or c==Duel.GetAttackTarget()
end

function s.batop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	--if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(500)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e1)
end

function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsFaceup() then return false end
	if c~=Duel.GetAttacker() and c~=Duel.GetAttackTarget() then return false end
	return Duel.GetBattleDamage(tp)>0
end

function s.damop(e,tp,eg,ep,ev,re,r,rp)
	local dam=Duel.GetBattleDamage(tp)
	if dam<=0 then return
	end
	Duel.ChangeBattleDamage(tp,math.floor(dam/2))
end
