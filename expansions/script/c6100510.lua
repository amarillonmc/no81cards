local s,id,o=GetID()

local SET_SHATTERED=0x616	   --「破碎世界」
local CHECK_CODE=id		 --内部检查标记：只有带此标记的发动效果才允许手发

function s.initial_effect(c)

	--①：双方回合，把手卡的这张卡丢弃，从以下效果选择1个发动
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)

	--②：这张卡召唤的场合才能发动。自己卡组1张「破碎世界」魔法·陷阱卡破坏
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end

--==================== ① 丢弃自身 ====================

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsDiscardable() end
	Duel.SendtoGrave(c,REASON_COST+REASON_DISCARD)
end

--●从卡组把1张「破碎世界」陷阱卡加入手卡
function s.thfilter(c)
	return c:IsSetCard(SET_SHATTERED) and c:IsType(TYPE_TRAP) and c:IsAbleToHand()
end

--●这个回合可以把「破碎世界」通常陷阱卡当作持有「破坏1只怪兽」效果的通常陷阱卡从手卡发动
function s.trapfilter(c)
	return c:IsSetCard(SET_SHATTERED) and c:GetType()==TYPE_TRAP
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 各效果1回合各能使用1次，通过两个独立的 FlagEffect 控制
	local b1=Duel.GetFlagEffect(tp,id)==0 and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
	local b2=Duel.GetFlagEffect(tp,id+1)==0
	if chk==0 then return b1 or b2 end
	
	local ops={}
	local opval={}
	local off=1
	if b1 then
		ops[off]=aux.Stringid(id,1) -- "从卡组把1张「破碎世界」魔法卡加入手卡"
		opval[off]=1
		off=off+1
	end
	if b2 then
		ops[off]=aux.Stringid(id,2) -- "手卡「破碎世界」速攻魔法卡可当作赋予抗性发动"
		opval[off]=2
		off=off+1
	end
	
	local op=Duel.SelectOption(tp,table.unpack(ops))
	local sel=opval[op+1]
	e:SetLabel(sel)
	
	-- 记录该分支本回合已被使用（不加OATH，即便被无效也算使用过）
	Duel.RegisterFlagEffect(tp,id+(sel-1),RESET_PHASE+PHASE_END,0,1)
	
	if sel==1 then
		e:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	else
		e:SetCategory(0)
	end
end

function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if op==1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
			Duel.RegisterFlagEffect(tp,id+100,RESET_PHASE+PHASE_END,0,1)
		end
	elseif op==2 then
		Duel.RegisterFlagEffect(tp,id+101,RESET_PHASE+PHASE_END,0,1)
		s.enable_hand_use(tp,e:GetHandler())
	end
end

--==================== ①● 赋予手卡通常陷阱「代用发动」 ====================

--注册玩家自身的 flag effect：回合结束注销；每次卡加入手卡时不入连锁地重新检测
function s.enable_hand_use(tp,c)
	--先给当前手卡注册
	s.refresh_hand(tp)

	--之后每次有卡加入手卡时重新检测（EVENT_TO_HAND / EVENT_DRAW 均为不入连锁的永续处理）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_TO_HAND)
	e1:SetOperation(s.refresh_op)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)

	local e2=e1:Clone()
	e2:SetCode(EVENT_DRAW)
	Duel.RegisterEffect(e2,tp)
end

function s.refresh_op(e,tp,eg,ep,ev,re,r,rp)
	s.refresh_hand(tp)
end

function s.refresh_hand(tp)
	local g=Duel.GetMatchingGroup(s.trapfilter,tp,LOCATION_HAND,0,nil)
	for tc in aux.Next(g) do
		s.register_use(tc)
	end
end

--给1张符合条件的通常陷阱注册「从手卡发动，作为持有该破坏效果的通常陷阱卡使用」的发动效果
function s.register_use(c)
	if c:GetFlagEffect(id+200)~=0 then return end
	c:RegisterFlagEffect(id+200,RESET_PHASE+PHASE_END,0,1)

	--这个回合可以从手卡发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e0:SetCost(s.handcost)
	e0:SetReset(RESET_PHASE+PHASE_END)
	c:RegisterEffect(e0)

	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,4))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetLabel(CHECK_CODE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(s.ptg)
	e1:SetOperation(s.pop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	c:RegisterEffect(e1)
end

--内部检查：手发许可的cost会收到第10个参数（正在检查的发动效果），
--只有带 CHECK_CODE 标记的「代用发动」效果才能通过；卡本身的原本效果不能借此手发。
function s.handcost(e,tp,eg,ep,ev,re,r,rp,chk,ae)
	if chk==0 then
		--旧核心若没有传第10个参数，则退化为不限制，保证手发仍可用
		return ae==nil or ae:GetLabel()==CHECK_CODE
	end
end

--以场上1只怪兽为对象
function s.ptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsType(TYPE_MONSTER) end
	if chk==0 then return Duel.IsExistingTarget(Card.IsType,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,TYPE_MONSTER) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	Duel.SelectTarget(tp,Card.IsType,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,TYPE_MONSTER)
end

--那只怪兽破坏
function s.pop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		Duel.Destroy(tc,REASON_EFFECT)
	end
end

--==================== ② 召唤成功：破坏卡组1张「破碎世界」魔法·陷阱 ====================

function s.desfilter(c)
	return c:IsSetCard(SET_SHATTERED) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToGrave()
end

function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.desfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_DECK)
end

function s.desop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectMatchingCard(tp,s.desfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.Destroy(g,REASON_EFFECT)
	end
end