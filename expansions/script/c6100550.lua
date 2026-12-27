--影显过曝
local s,id,o=GetID()
function s.initial_effect(c)
	--手卡发动条件：把自己的手卡·场上1张其他「影显」卡除外
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,0))
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e0:SetCondition(s.handcon)
	c:RegisterEffect(e0)
	--①：自己场上全部表侧「影显」怪兽直到连锁处理结束时变里侧守备，并由玩家提供抗性
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	--②：把墓地的这张卡除外，自己场上在作为超量素材中的1只「影显」怪兽加入手卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+100000000)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
function s.posfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x5615) and c:IsCanTurnSet()
end
function s.cfilter(c,tp)
	return c:IsSetCard(0x5615) and c:IsAbleToRemoveAsCost()
		and Duel.IsExistingMatchingCard(s.posfilter,tp,LOCATION_MZONE,0,1,c)
end
function s.handcon(e)
	local c=e:GetHandler()
	return Duel.IsExistingMatchingCard(s.cfilter,e:GetHandlerPlayer(),LOCATION_HAND+LOCATION_ONFIELD,0,1,c,e:GetHandlerPlayer())
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		if c:IsLocation(LOCATION_HAND) then
			return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,c,tp)
		end
		return true
	end
	if c:IsStatus(STATUS_ACT_FROM_HAND) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,c,tp)
		Duel.Remove(g,POS_FACEUP,REASON_COST)
	end
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.posfilter,tp,LOCATION_MZONE,0,1,nil) end
	local g=Duel.GetMatchingGroup(s.posfilter,tp,LOCATION_MZONE,0,nil)
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,#g,0,0)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(s.posfilter,tp,LOCATION_MZONE,0,nil)
	if #g==0 then return end
	local posmap={}
	for tc in aux.Next(g) do
		posmap[tc]=tc:GetPosition()
	end
	if Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)>0 then
		local fg=Group.CreateGroup()
		for tc in aux.Next(g) do
			if tc:IsLocation(LOCATION_MZONE) and tc:IsPosition(POS_FACEDOWN_DEFENSE) then
				fg:AddCard(tc)
			end
		end
		if #fg>0 then
			for tc in aux.Next(fg) do
				tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_PHASE+PHASE_END,0,1,posmap[tc])
				--由玩家提供抗性（避免因变成里侧或翻回表侧而重置丢失，且通过 EFFECT_FLAG_SET_AVAILABLE 对里侧怪兽生效）
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_FIELD)
				e1:SetCode(EFFECT_IMMUNE_EFFECT)
				e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
				e1:SetTargetRange(LOCATION_MZONE,0)
				e1:SetLabelObject(tc)
				e1:SetTarget(s.immtg)
				e1:SetValue(s.immval)
				e1:SetReset(RESET_CHAIN)
				Duel.RegisterEffect(e1,tp)
			end
			--连锁处理结束时翻回表侧（恢复原本表示形式）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e2:SetCode(EVENT_CHAIN_END)
			e2:SetOperation(s.flipop)
			e2:SetReset(RESET_PHASE+PHASE_END)
			Duel.RegisterEffect(e2,tp)
		end
	end
end
function s.immtg(e,c)
	return c==e:GetLabelObject()
end
function s.immval(e,re)
	if not (re:GetHandlerPlayer()~=e:GetHandlerPlayer() and re:IsActivated()) then return false end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return true end
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	return not g or not g:IsContains(e:GetLabelObject())
end
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(function(c) return c:GetFlagEffect(id)>0 end,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if #g>0 then
		local ag=Group.CreateGroup()
		local dg=Group.CreateGroup()
		for tc in aux.Next(g) do
			local pos=tc:GetFlagEffectLabel(id)
			tc:ResetFlagEffect(id)
			if tc:IsFacedown() then
				if pos==POS_FACEUP_ATTACK then
					ag:AddCard(tc)
				else
					dg:AddCard(tc)
				end
			end
		end
		if #ag+#dg>0 then
			Duel.Hint(HINT_CARD,0,id)
			if #ag>0 then Duel.ChangePosition(ag,POS_FACEUP_ATTACK) end
			if #dg>0 then Duel.ChangePosition(dg,POS_FACEUP_DEFENSE) end
		end
	end
	e:Reset()
end
function s.thfilter(c)
	return c:IsSetCard(0x5615) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetOverlayGroup(tp,1,0):IsExists(s.thfilter,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_OVERLAY)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetOverlayGroup(tp,1,0):Filter(s.thfilter,nil)
	if #g==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if tc then
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		if tc:IsLocation(LOCATION_HAND) then
			Duel.ConfirmCards(1-tp,tc)
		end
	end
end