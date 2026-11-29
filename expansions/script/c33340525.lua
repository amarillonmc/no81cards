local s,id=GetID()
function s.initial_effect(c)
	--连接召唤
	c:EnableReviveLimit()
	aux.AddCodeList(c,33344455)
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_SPELLCASTER),2,6,s.lcheck)
	aux.EnableChangeCode(c,33344455,LOCATION_MZONE+LOCATION_GRAVE)
	--
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EVENT_SPSUMMON_SUCCESS)
	e0:SetOperation(s.op)
	c:RegisterEffect(e0)
	--①效果-1：启动效果（没有场地时，仅限主要阶段）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_IGNITION) -- 变更为启动效果
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN) -- 维持连锁限制，不限次数但Cost增加
	e1:SetCondition(s.ef1con1)	   -- 条件：无场地
	e1:SetCost(s.ef1cost)
	e1:SetOperation(s.ef1op)
	c:RegisterEffect(e1)

	--①效果-2：二速效果（有场地时，自由时机）
	local e12=Effect.CreateEffect(c)
	e12:SetDescription(aux.Stringid(id,0))
	e12:SetCategory(CATEGORY_TOGRAVE)
	e12:SetType(EFFECT_TYPE_QUICK_O) -- 变更为二速
	e12:SetCode(EVENT_FREE_CHAIN)
	e12:SetRange(LOCATION_MZONE)
	e12:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e12:SetCondition(s.ef1con2)	  -- 条件：有场地
	e12:SetCost(s.ef1cost)
	e12:SetOperation(s.ef1op)
	c:RegisterEffect(e12)
	
	--②效果：墓地特召 (决斗中1次)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+EFFECT_COUNT_CODE_DUEL)
	e2:SetCondition(s.ef2con)
	e2:SetTarget(s.ef2tg)
	e2:SetOperation(s.ef2op)
	c:RegisterEffect(e2)
	
	--③效果：无效并除外+负面效果
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_NEGATE+CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.ef3con)
	e3:SetTarget(s.ef3tg)
	e3:SetOperation(s.ef3op)
	c:RegisterEffect(e3)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsCode(33344455) then
		Duel.RegisterFlagEffect(c:GetSummonPlayer(),33340601,0,0,1)
	end
end
--连接素材检查：必须包含「再绽的蓝翠雀」(33344455)
function s.lcheck(g,lc)
	return g:IsExists(Card.IsCode,1,nil,33344455)
end

-- 辅助函数：检查场地魔法（魔法族之里 33340540）
function s.field_filter(c)
	return c:IsFaceup() and c:IsCode(33340540)
end

-- ①效果 Condition 1：没有场地时（且对方场上有怪兽）
function s.ef1con1(e,tp,eg,ep,ev,re,r,rp)
	return not Duel.IsExistingMatchingCard(s.field_filter,tp,LOCATION_FZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(nil,tp,0,LOCATION_MZONE,1,nil)
end

-- ①效果 Condition 2：有场地时（且对方场上有怪兽）
function s.ef1con2(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.field_filter,tp,LOCATION_FZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(nil,tp,0,LOCATION_MZONE,1,nil)
end

-- ①效果 Cost (共用)
function s.cost_filter(c)
	return c:IsRace(RACE_SPELLCASTER) and (c:IsFaceup() or c:IsLocation(LOCATION_HAND)) and c:IsAbleToGraveAsCost()
end

function s.ef1cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 计算Cost数量：基础1 + 本回合已发动次数
	-- 注意：两个效果共用同一个id作为Flag，所以发动次数是共享的
	local ct=Duel.GetFlagEffect(tp,id)
	local req=1+ct
	if chk==0 then return Duel.IsExistingMatchingCard(s.cost_filter,tp,LOCATION_HAND+LOCATION_MZONE,0,req,nil) end
	
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cost_filter,tp,LOCATION_HAND+LOCATION_MZONE,0,req,req,nil)
	Duel.SendtoGrave(g,REASON_COST)
end

-- ①效果 Operation (共用)
function s.ef1op(e,tp,eg,ep,ev,re,r,rp)
	-- 注册Flag，使下一次发动Cost增加
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
	
	-- 对方必须送墓 (规则送墓，无视抗性)
	local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
	if g:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_TOGRAVE)
		local sg=g:Select(1-tp,1,1,nil)
		Duel.HintSelection(sg)
		Duel.SendtoGrave(sg,REASON_RULE)
	end
end

--②效果逻辑
function s.cfilter2(c,tp,sc)
	-- 过滤：非自身、魔法师族、控制者是自己
	if c==sc or not c:IsRace(RACE_SPELLCASTER) or not c:IsControler(tp) then return false end
	-- 必须是作为Cost送去墓地
	if not c:IsReason(REASON_COST) then return false end
	
	-- 检查原因效果
	local rc=c:GetReasonEffect()
	if not rc then return false end
	local h=rc:GetHandler()
	
	-- 原因效果必须是：魔法卡 或 魔法师族怪兽的效果
	local is_spell = rc:IsActiveType(TYPE_SPELL)
	local is_caster_monster = h:IsType(TYPE_MONSTER) and h:IsRace(RACE_SPELLCASTER)
	
	return is_spell or is_caster_monster
end

function s.ef2con(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter2,1,nil,tp,e:GetHandler())
end

function s.ef2tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end

function s.ef2op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end

--③效果逻辑
function s.ef3con(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 必须是从墓地特召的状态
	return c:IsSummonLocation(LOCATION_GRAVE) 
		and rp==1-tp and Duel.IsChainNegatable(ev)
end

function s.ef3tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
	end
end

function s.ef3op(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		Duel.Remove(eg,POS_FACEUP,REASON_EFFECT)
		
	end
end

