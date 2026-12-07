--源于深渊的恶魔
local s,id,o=GetID()
function s.initial_effect(c)
	--自己场上有暗属性怪兽存在的场合，这张卡在盖放的回合也能发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e0:SetCondition(s.setactcon)
	c:RegisterEffect(e0)

	--①：双方墓地最多3张卡里侧除外，并让决斗中追加效果适用
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(s.rmtg)
	e1:SetOperation(s.rmop)
	c:RegisterEffect(e1)

	--②：被效果送去墓地的场合，场上1张表侧卡回手
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,3))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.thcon)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end

-- === 盖放当回合发动条件 ===
function s.setconfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_DARK)
end
function s.setactcon(e)
	return Duel.IsExistingMatchingCard(s.setconfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end

-- === 效果①：里侧除外与注册整局光环 ===
function s.rmfilter(c,tp)
	return c:IsAbleToRemove(tp,POS_FACEDOWN)
end

function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,tp) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,PLAYER_ALL,LOCATION_GRAVE)
end

function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.rmfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,1,3,nil,tp)
	if #g>0 then
		Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT)
	end
	
	-- 自己没有把以下效果适用过的场合，再让以下效果适用（整局有效）
	if Duel.GetFlagEffect(tp,id+1)==0 then
		local c=e:GetHandler()
		-- 注册整局有效的永久Flag（Reset为0）
		Duel.RegisterFlagEffect(tp,id+1,0,0,1)
		
		-- 客户端UI光环提示
		local e_hint=Effect.CreateEffect(c)
		e_hint:SetType(EFFECT_TYPE_FIELD)
		e_hint:SetCode(0)
		e_hint:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
		e_hint:SetDescription(aux.Stringid(id,1)) -- "源于深渊的恶魔：暗属性「破碎世界」在场时，陷阱效果可追加无效"
		e_hint:SetTargetRange(1,0)
		Duel.RegisterEffect(e_hint,tp)
		
		-- 注册整局生效的连续监听（处理自己发动的陷阱卡效果）
		local e_eff=Effect.CreateEffect(c)
		e_eff:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e_eff:SetCode(EVENT_CHAIN_SOLVING)
		e_eff:SetCondition(s.chcon)
		e_eff:SetOperation(s.chop)
		Duel.RegisterEffect(e_eff,tp)
	end
end

-- === 整局效果：给己方陷阱卡效果追加无效 ===
function s.bwfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x616) and c:IsAttribute(ATTRIBUTE_DARK)
end

function s.disfilter(c)
	-- 场上表侧表示卡（排除正在结算即将送墓的通常魔陷，以及已经被无效化的卡）
	return c:IsFaceup() and not c:IsDisabled()
end

function s.chcon(e,tp,eg,ep,ev,re,r,rp)
	-- 自己发动的陷阱卡效果，本回合未使用过此追加(id+2每回合刷新)，且场上有暗属性「破碎世界」怪兽
	return rp==tp and re:IsActiveType(TYPE_TRAP)
		and Duel.GetFlagEffect(tp,id+1)>0
		and Duel.GetFlagEffect(tp,id+2)==0
		and Duel.IsExistingMatchingCard(s.bwfilter,tp,LOCATION_MZONE,0,1,nil)
end

function s.chop(e,tp,eg,ep,ev,re,r,rp)
	-- 保证场上有可供无效的表侧表示卡
	if not Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) then return end
	
	if Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(id,2)) then -- "是否给该陷阱卡的效果加上「选场上1张表侧表示卡无效」？"
		-- 注册本回合已使用标记，回合结束自动刷新
		Duel.RegisterFlagEffect(tp,id+2,RESET_PHASE+PHASE_END,0,1)
		Duel.Hint(HINT_CARD,0,id)
		
		local te=re
		local op0=te:GetOperation() or (function() end)
		
		-- 闭包覆写：保留该陷阱卡自身的上下文 (e, tp)
		local op1=function(e,tp,eg,ep,ev,re,r,rp)
			-- 1. 立即恢复原函数，避免多重调用污染
			e:SetOperation(op0)
			
			-- 2. 执行该陷阱卡原本的操作
			op0(e,tp,eg,ep,ev,re,r,rp)
			
			local c=e:GetHandler()
			-- 3. 检测是否为永续陷阱卡，若是则取消送墓，防止修改效果后自然送去墓地
			if c:IsType(TYPE_TRAP) and c:IsType(TYPE_CONTINUOUS) and c:IsRelateToEffect(e) then
				c:CancelToGrave()
			end
			
			-- 4. 执行追加的效果：选场上1张表侧表示卡的效果无效化
			local g=Duel.GetMatchingGroup(s.disfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
			if #g>0 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)
				local sg=g:Select(tp,1,1,nil)
				local tc=sg:GetFirst()
				if tc then
					Duel.HintSelection(sg)
					Duel.NegateRelatedChain(tc,RESET_TURN_SET)
					
					local e1=Effect.CreateEffect(c)
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
					e1:SetCode(EFFECT_DISABLE)
					e1:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e1)
					
					local e2=Effect.CreateEffect(c)
					e2:SetType(EFFECT_TYPE_SINGLE)
					e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
					e2:SetCode(EFFECT_DISABLE_EFFECT)
					e2:SetValue(RESET_TURN_SET)
					e2:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e2)
					
					if tc:IsType(TYPE_TRAPMONSTER) then
						local e3=Effect.CreateEffect(c)
						e3:SetType(EFFECT_TYPE_SINGLE)
						e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
						e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
						e3:SetReset(RESET_EVENT+RESETS_STANDARD)
						tc:RegisterEffect(e3)
					end
				end
			end
		end
		
		te:SetOperation(op1)
		
		-- 兜底还原：无论该连锁结算完毕或被无效，均保证还原原本的 op0
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetCode(EVENT_CHAIN_SOLVED)
		e1:SetCountLimit(1)
		e1:SetLabel(ev)
		e1:SetCondition(function(e_evt,tp_evt,eg_evt,ep_evt,ev_evt,re_evt,r_evt,rp_evt) return ev_evt==e_evt:GetLabel() end)
		e1:SetOperation(function(e_evt,tp_evt,eg_evt,ep_evt,ev_evt,re_evt,r_evt,rp_evt) re_evt:SetOperation(op0) end)
		e1:SetReset(RESET_CHAIN)
		Duel.RegisterEffect(e1,tp)
		
		local e2=e1:Clone()
		e2:SetCode(EVENT_CHAIN_NEGATED)
		Duel.RegisterEffect(e2,tp)
	end
end

-- === 效果②：被效果送墓，表侧卡回手 ===
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_EFFECT)
end

function s.thfilter(c)
	return c:IsFaceup() and c:IsAbleToHand()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,PLAYER_ALL,LOCATION_ONFIELD)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	if #g>0 then
		Duel.HintSelection(g)
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end