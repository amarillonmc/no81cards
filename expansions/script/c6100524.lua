--调和=纷争
local s,id,o=GetID()
function s.initial_effect(c)
	--场上有光·暗属性怪兽存在的场合，这张卡在盖放的回合也能发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e0:SetCondition(s.setactcon)
	c:RegisterEffect(e0)

		local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	c:RegisterEffect(e1)

	--①：翻开的同时直接发动①效果
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.cost)
	e2:SetTarget(s.target)
	e2:SetOperation(s.operation)
	c:RegisterEffect(e2)

end

-- === 盖放当回合发动条件 ===
function s.setconfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK)
end
function s.setactcon(e)
	-- 双方场上有光·暗属性怪兽存在
	return Duel.IsExistingMatchingCard(s.setconfilter,e:GetHandlerPlayer(),LOCATION_MZONE,LOCATION_MZONE,1,nil)
end

-- === 效果①：确认怪兽、送墓并适用效果 ===
function s.cpfilter(c,is_light,is_dark)
	if not (c:IsSetCard(0x616) and c:IsAbleToGrave()) then return false end
	-- 光属性：通常·速攻魔法卡
	local ok_spell = is_light and c:IsType(TYPE_SPELL) and not c:IsType(TYPE_CONTINUOUS+TYPE_EQUIP+TYPE_FIELD+TYPE_RITUAL)
	-- 暗属性：通常陷阱卡
	local ok_trap = is_dark and c:IsType(TYPE_TRAP) and not c:IsType(TYPE_CONTINUOUS+TYPE_COUNTER)
	if not (ok_spell or ok_trap) then return false end
	-- 检验那张卡当前能否满足发动条件（忽略Cost）
	return c:CheckActivateEffect(false,true,false)~=nil
end

function s.cfilter(c,tp)
	if not (c:IsSetCard(0x616) and c:IsType(TYPE_MONSTER)) then return false end
	if not ((c:IsLocation(LOCATION_HAND) and not c:IsPublic()) or (c:IsLocation(LOCATION_MZONE) and c:IsFaceup())) or (c:IsLocation(LOCATION_GRAVE)) then return false end
	local is_light = c:IsAttribute(ATTRIBUTE_LIGHT)
	local is_dark = c:IsAttribute(ATTRIBUTE_DARK)
	if not (is_light or is_dark) then return false end
	-- 必须确认怪兽后，卡组里有对应属性可以送墓并适用的魔陷
	return Duel.IsExistingMatchingCard(s.cpfilter,tp,LOCATION_DECK,0,1,nil,is_light,is_dark)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,1,nil,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil,tp)
	local tc=g:GetFirst()
	if tc:IsLocation(LOCATION_HAND) then
		Duel.ConfirmCards(1-tp,tc)
		Duel.ShuffleHand(tp)
	else
		Duel.HintSelection(g)
	end
	-- 保存被确认怪兽的光·暗属性信息
	e:SetLabel(tc:GetAttribute()&(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK))
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end -- 合法性已在 Cost 中验证
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end

function s.operation(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsRelateToEffect(e) then return end
	local attr=e:GetLabel()
	local is_light=(attr&ATTRIBUTE_LIGHT)~=0
	local is_dark=(attr&ATTRIBUTE_DARK)~=0
	
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cpfilter,tp,LOCATION_DECK,0,1,1,nil,is_light,is_dark)
	local tc=g:GetFirst()
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_GRAVE) then
		local te,ceg,cep,cev,cre,r,rp=tc:CheckActivateEffect(false,true,true)
		if te then
			-- 清除残留的Label以免干扰被复制卡片内部的Label使用
			e:SetLabel(0)
			e:SetLabelObject(nil)
			Duel.ClearTargetCard()
			local tg=te:GetTarget()
			if tg then tg(e,tp,ceg,cep,cev,cre,r,rp,1) end
			local op=te:GetOperation()
			if op then op(e,tp,ceg,cep,cev,cre,r,rp) end
		end
	end
end