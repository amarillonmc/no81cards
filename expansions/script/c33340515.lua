--再绽的蓝翠雀
local s,id=GetID()
function s.initial_effect(c)
	-- 记述「心之石」(33340530) 和 自身(用于被检索/被记述)
	aux.AddCodeList(c,33344455)
	c:EnableReviveLimit()
	-- ①：仪式召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.e1cost)
	e1:SetTarget(s.e1tg)
	e1:SetOperation(s.e1op)
	c:RegisterEffect(e1)

	-- ②：适用效果
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id+1)
	e2:SetTarget(s.e2tg)
	e2:SetOperation(s.e2op)
	c:RegisterEffect(e2)

	-- ③：卡组顶堆叠
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCountLimit(1,id+2)
	e3:SetCondition(s.e3con)
	e3:SetTarget(s.negtg)
	e3:SetOperation(s.negop)
	c:RegisterEffect(e3)
s.alice_effect=e3
end

-- 约定的效果标记ID

-- ①效果部分
function s.costfilter(c)
	return c:IsCode(33340530) and not c:IsPublic()
end
function s.e1cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,1,nil)
	Duel.ConfirmCards(1-tp,g)
	Duel.ShuffleHand(tp)
end
function s.e1tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
function s.e1op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 记录之前的区域，用于判断是否从墓地特召
		local prev_loc=c:GetLocation()
		
		-- 当作仪式召唤特殊召唤 (参数: false, true)
		c:SetMaterial(nil)
		if Duel.SpecialSummon(c,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then
			-- 如果是从墓地特召的场合
			if prev_loc==LOCATION_GRAVE then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
				local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_HAND,0,1,1,nil)
				if #g>0 then
					Duel.BreakEffect()
					Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
				end
			end
			c:CompleteProcedure()
		end
	end
end

--- ②效果部分

-- 【核心修复】通用获取函数
-- 不管是自己还是别人，都通过卡号去全局脚本表里找
function s.get_alice_effect(c)
	-- 1. 获取卡片原本的卡号 (33344455 或 其他记述卡的ID)
	local code = c:GetOriginalCode()
	
	-- 2. 在全局表 _G 中查找对应的脚本表
	-- 比如卡号是 33344455，就找 _G["c33344455"]
	local mt = _G["c" .. code]
	
	-- 3. 如果找到了表，返回里面的 alice_effect
	return mt and mt.alice_effect
end

function s.e2filter(c,e,tp,eg,ep,ev,re,r,rp)
	-- 1. 基础检查：场上/墓地 + 记述本家
	if not (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)) then return false end
	if not aux.IsCodeListed(c,33344455) then return false end
	
	-- 2. 【调用修复后的获取函数】
	local te = s.get_alice_effect(c)
	
	-- 如果没找到效果，或者效果无效，返回 false
	if not te then return false end

	-- 3. 模拟检查 Target 是否满足
	local tg = te:GetTarget()
	return not tg or tg(e,tp,eg,ep,ev,re,r,rp,0,nil)
end

function s.e2tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE+LOCATION_GRAVE) and chkc:IsControler(tp) and s.e2filter(chkc,e,tp,eg,ep,ev,re,r,rp) end
	
	if chk==0 then 
		return Duel.IsExistingTarget(s.e2filter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil,e,tp,eg,ep,ev,re,r,rp) 
	end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,s.e2filter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil,e,tp,eg,ep,ev,re,r,rp)
	local tc=g:GetFirst()
	
	-- 【调用修复后的获取函数】
	local te = s.get_alice_effect(tc)
	
	Duel.ClearOperationInfo(0)
	e:SetLabelObject(te)
	
	-- 【重要】保留取对象抗性
	-- 必须加上 EFFECT_FLAG_CARD_TARGET，否则复制不取对象的效果（如翻卡组）时会丢失对象关系
	local original_prop = te:GetProperty() or 0
	e:SetProperty(original_prop | EFFECT_FLAG_CARD_TARGET)
	
	local tg=te:GetTarget()
	if tg then 
		tg(e,tp,eg,ep,ev,re,r,rp,1) 
	end
end

function s.e2op(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	if not te then return end
	
	local op=te:GetOperation()
	if op then 
		op(e,tp,eg,ep,ev,re,r,rp) 
	end
end

-- ③效果部分
function s.e3con(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	local rc=re:GetHandler()
	local is_spellcaster = rc:IsRace(RACE_SPELLCASTER) and rc:IsType(TYPE_MONSTER)
	local is_spell = rc:IsType(TYPE_SPELL)
	return (r&REASON_COST)~=0 and (is_spellcaster or is_spell)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk) 
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,1,nil) end 
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.SelectMatchingCard(tp,aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,1,1,nil):GetFirst()
	if tc then
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_DISABLE) 
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END) 
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		tc:RegisterEffect(e2)
		if tc:IsType(TYPE_TRAPMONSTER) then
			local e3=e1:Clone()
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			tc:RegisterEffect(e3)
		end
	end
end