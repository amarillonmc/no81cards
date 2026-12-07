--幽域诞地机关 毒箭机栝
--卡片代码:33300653
local s,id,o=GetID()
local SET_YUUKI=0xa569		--「幽域诞地」
local SET_TANCHI=0x569		--「诞地」
local STATUS_SET_TURN=STATUS_SET_TURN or 0x10

local function IsContTrap(c)
	return c:IsType(TYPE_TRAP) and c:IsType(TYPE_CONTINUOUS)
end

--① 发动后在卡上显示「已发动」提示（strings[3]，随离场清除）
function s.usedhint(c)
	local e9=Effect.CreateEffect(c)
	e9:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e9:SetProperty(EFFECT_FLAG_CLIENT_HINT)
	e9:SetDescription(aux.Stringid(id,3))
	e9:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e9)
end

function s.initial_effect(c)
	--这张卡也能把自己手卡·场上1张永续陷阱卡或「诞地」卡送去墓地，在盖放的回合发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCost(s.actcost)
	c:RegisterEffect(e0)
	local e0b=Effect.CreateEffect(c)
	e0b:SetType(EFFECT_TYPE_SINGLE)
	e0b:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	c:RegisterEffect(e0b)
	--①：只在这张卡在场上表侧表示存在才有1次，以这张卡以外场上1张表侧表示卡为对象才能发动。
	--    那张卡的效果直到回合结束时无效化，给与对方500伤害。
	--    「表侧表示存在才有1次」= 卡片标记（flag）判定：标记在「发动宣言时」（target 阶段）写入，
	--    因此发动被无效也视作已使用；标记随离场（RESETS_STANDARD）清除，离场后再上场即为新的一次。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCondition(s.discon)
	e1:SetTarget(s.distg)
	e1:SetOperation(s.disop)
	c:RegisterEffect(e1)
	--②：自己场上的「幽域诞地」怪兽进行战斗的场合，那只对方怪兽的攻击力下降1000。
	--    不入连锁效果：以连续效果（EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS）挂在
	--    EVENT_BATTLE_START 上，事件到来即直接处理，不进入连锁、不占用连锁块，
	--    对手无法对应发动卡片。下降为「永久」（不是回合结束时复原）：
	--    对那只对方怪兽注册 EFFECT_UPDATE_ATTACK -1000 的遗留效果，
	--    只要该怪兽仍在场上表侧表示就持续适用（离场/翻面时消失），跨回合有效。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_BATTLE_START)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(s.batcon)
	e2:SetOperation(s.batop)
	c:RegisterEffect(e2)
	--③：这个卡名的③的效果1回合只能使用1次。以这张卡以外自己场上·墓地1张永续陷阱卡为对象才能发动。
	--    墓地的这张卡在自己场上盖放，作为对象的卡回到卡组。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_TODECK)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCountLimit(1,id)
	e4:SetTarget(s.settg)
	e4:SetOperation(s.setop)
	c:RegisterEffect(e4)
end
--发动代价（仅在盖放的回合发动时需要支付）：自己手卡·场上1张永续陷阱卡或「诞地」卡送去墓地
function s.cfilter(c)
	return (IsContTrap(c) or c:IsSetCard(SET_TANCHI)) and c:IsAbleToGraveAsCost()
end
function s.actcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return not c:IsStatus(STATUS_SET_TURN)
			or Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD+LOCATION_HAND,0,1,c)
	end
	if not c:IsStatus(STATUS_SET_TURN) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_ONFIELD+LOCATION_HAND,0,1,1,c)
	Duel.SendtoGrave(g,REASON_COST)
end
--①：只在这张卡在场上表侧表示存在才有1次（不是每回合重置）
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsFaceup() and c:GetFlagEffect(id)==0
end
--对象：这张卡以外场上1张「表侧表示」的卡（怪兽区·魔法与陷阱区，含灵摆·场地区）
function s.disfilter(c,ec)
	return c~=ec and c:IsFaceup()
end
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_ONFIELD) and s.disfilter(chkc,c) end
	if chk==0 then return c:GetFlagEffect(id)==0
		and Duel.IsExistingTarget(s.disfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c,c) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local g=Duel.SelectTarget(tp,s.disfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,c,c)
	--使用记录写在「发动宣言时」（target 阶段）：发动被无效也视作已使用，表侧表示在场期间不能再发动
	c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1)
	s.usedhint(c)
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
end
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
	end
	Duel.Damage(1-tp,500,REASON_EFFECT)
end
--②（不入连锁，永久下降）
function s.yuukifilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsType(TYPE_MONSTER) and c:IsSetCard(SET_YUUKI)
end
function s.batcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsFaceup() then return false end
	local ac=Duel.GetAttacker()
	local dc=Duel.GetAttackTarget()
	if not ac or not dc then return false end
	return (ac:IsControler(1-tp) and s.yuukifilter(dc,tp))
		or (dc:IsControler(1-tp) and s.yuukifilter(ac,tp))
end
function s.batop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ac=Duel.GetAttacker()
	local dc=Duel.GetAttackTarget()
	if not ac or not dc then return end
	local tc=nil
	if ac:IsControler(1-tp) and s.yuukifilter(dc,tp) then
		tc=ac
	elseif dc:IsControler(1-tp) and s.yuukifilter(ac,tp) then
		tc=dc
	end
	if not tc then return end
	--永久攻击力下降：遗留效果，只要那只怪兽仍在场上表侧表示就持续适用（跨回合，不随回合结束复原）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(-1000)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e1)
	Duel.Hint(HINT_CARD,0,id)
end
--③
function s.setfilter(c)
	return IsContTrap(c) and c:IsAbleToDeck()
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_ONFIELD+LOCATION_GRAVE) and chkc:IsControler(tp) and s.setfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.setfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,c) and c:IsSSetable() end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectTarget(tp,s.setfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,1,c)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,c,1,0,0)
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and Duel.SSet(tp,c)~=0 and tc:IsRelateToEffect(e) then
		Duel.SendtoDeck(tc,nil,2,REASON_EFFECT)
	end
end
