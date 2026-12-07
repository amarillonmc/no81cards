--幽域诞地机关 锐枪地刺
--卡片代码:33300654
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
	--①：只在这张卡在场上表侧表示存在才有1次，以双方墓地1张卡为对象才能发动。
	--    那张卡里侧表示除外，给予对方500伤害。
	--    「表侧表示存在才有1次」= 卡片标记（flag）判定：标记在「发动宣言时」（target 阶段）写入，
	--    因此发动被无效也视作已使用；标记随离场（RESETS_STANDARD）清除，离场后再上场即为新的一次。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCondition(s.remcon)
	e1:SetTarget(s.remtg)
	e1:SetOperation(s.remop)
	c:RegisterEffect(e1)
	--②：自己场上的「幽域诞地」怪兽进行战斗的场合，那只对方怪兽在伤害步骤结束时送去墓地。
	--    不入连锁效果：连续效果挂在 EVENT_DAMAGE_STEP_END 上，事件到来即直接处理，
	--    不进入连锁、不占用连锁块，对手无法对应发动卡片。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_DAMAGE_STEP_END)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(s.sencon)
	e2:SetOperation(s.senop)
	c:RegisterEffect(e2)
	--③：以这张卡以外自己场上·墓地1张永续陷阱卡为对象才能发动。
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
function s.remcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsFaceup() and c:GetFlagEffect(id)==0
end
function s.remfilter(c)
	return c:IsAbleToRemove()
end
function s.remtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and s.remfilter(chkc) end
	if chk==0 then return c:GetFlagEffect(id)==0
		and Duel.IsExistingTarget(s.remfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectTarget(tp,s.remfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil)
	--使用记录写在「发动宣言时」（target 阶段）：发动被无效也视作已使用，表侧表示在场期间不能再发动
	c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1)
	s.usedhint(c)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
end
function s.remop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and Duel.Remove(tc,POS_FACEDOWN,REASON_EFFECT)~=0 then
		Duel.Damage(1-tp,500,REASON_EFFECT)
	end
end
--②（不入连锁）：伤害步骤结束时把那只对方怪兽送去墓地
function s.yuukifilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsType(TYPE_MONSTER) and c:IsSetCard(SET_YUUKI)
end
function s.oppbattler(tp)
	local ac=Duel.GetAttacker()
	local dc=Duel.GetAttackTarget()
	if not ac or not dc then return nil end
	if s.yuukifilter(ac,tp) and dc:IsControler(1-tp) then return dc end
	if s.yuukifilter(dc,tp) and ac:IsControler(1-tp) then return ac end
	return nil
end
function s.sencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsFaceup() then return false end
	local tc=s.oppbattler(tp)
	return tc~=nil and tc:IsLocation(LOCATION_MZONE)
end
function s.senop(e,tp,eg,ep,ev,re,r,rp)
	local tc=s.oppbattler(tp)
	if not tc or not tc:IsLocation(LOCATION_MZONE) then return end
	Duel.Hint(HINT_CARD,0,id)
	Duel.SendtoGrave(tc,REASON_EFFECT)
end
--③
function s.setfilter(c,ec)
	return c~=ec and IsContTrap(c) and c:IsAbleToDeck()
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_ONFIELD+LOCATION_GRAVE) and chkc:IsControler(tp) and s.setfilter(chkc,c) end
	if chk==0 then return Duel.IsExistingTarget(s.setfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,c,c) and c:IsSSetable() end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectTarget(tp,s.setfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,1,c,c)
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
