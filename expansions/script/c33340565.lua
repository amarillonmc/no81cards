-- 魔装·引离
local s,id=GetID()
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合只能选其中任意1个使用1次。
	
	-- 【盖放回合发动的判定条件】
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e0:SetCondition(s.actcon)
	c:RegisterEffect(e0)

	-- ①：宣言卡名，本回合1次无效并除外
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ②：除外自己，送墓魔法师族，苏生仪式并适用③效果
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)

	-- 注册卡名记述
	aux.AddCodeList(c,33340500,33344455)
end

-- 【通用获取标记效果函数】
function s.get_alice_effect(c)
	local code = c:GetOriginalCode()
	local mt = _G["c" .. code]
	return mt and mt.alice_effect
end

-- 【盖放发动的条件】
function s.actfilter(c)
	return c:IsFaceup() and c:IsCode(33340500)
end
function s.actcon(e)
	return Duel.IsExistingMatchingCard(s.actfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
end

-- 【效果①】
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	
	-- 收集当前连锁上已经发动过效果的怪兽卡名
	local ex_codes={}
	for i=1,Duel.GetCurrentChain() do
		local te=Duel.GetChainInfo(i,CHAININFO_TRIGGERING_EFFECT)
		if te and te:IsActiveType(TYPE_MONSTER) then
			local tc=te:GetHandler()
			local c1,c2=tc:GetOriginalCodeRule()
			table.insert(ex_codes,c1)
			if c2 then table.insert(ex_codes,c2) end
		end
	end
	
	-- 动态构建选卡界面的 OPCode 堆栈，屏蔽已有卡名
	local ac=0
	if #ex_codes>0 then
		local op={}
		table.insert(op,TYPE_MONSTER)
		table.insert(op,OPCODE_ISTYPE)
		for _,code in ipairs(ex_codes) do
			table.insert(op,code)
			table.insert(op,OPCODE_ISCODE)
			table.insert(op,OPCODE_NOT)
			table.insert(op,OPCODE_AND)
		end
		ac=Duel.AnnounceCard(tp,table.unpack(op))
	else
		-- 如果连锁上没有怪兽发过效果，就正常随便宣言怪兽
		ac=Duel.AnnounceCard(tp,TYPE_MONSTER,OPCODE_ISTYPE)
	end
	
	Duel.SetTargetParam(ac)
	Duel.SetOperationInfo(0,CATEGORY_ANNOUNCE,nil,0,tp,0)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local ac=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	local c=e:GetHandler()
	-- 注册一个暗置的后续阻挡效果
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAIN_SOLVING)
	e1:SetLabel(ac)
	e1:SetCountLimit(1) -- 这个回合有1次
	e1:SetCondition(s.negcon)
	e1:SetOperation(s.negop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查发动的卡是否是宣言的卡，且效果可被无效
	return re:IsActiveType(TYPE_MONSTER) and re:GetHandler():IsOriginalCodeRule(e:GetLabel()) 
		and Duel.IsChainDisablable(ev)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_CARD,0,id) -- 触发时闪一下这张陷阱卡作为提示
	local rc=re:GetHandler()
	if Duel.NegateEffect(ev) and rc:IsRelateToEffect(re) then
		Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)
	end
end

-- 【效果②】
function s.costfilter2(c,e,tp)
	-- 送去墓地的怪兽代价判定
	return c:IsFaceup() and c:IsRace(RACE_SPELLCASTER) and c:IsAbleToGraveAsCost()
		and Duel.GetMZoneCount(tp,c)>0
end
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then 
		return c:IsAbleToRemoveAsCost()
		   and Duel.IsExistingMatchingCard(s.costfilter2,tp,LOCATION_MZONE,0,1,nil,e,tp)
	end
	-- 除外自己
	Duel.Remove(c,POS_FACEUP,REASON_COST)
	-- 把场上魔法师族送墓
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.costfilter2,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc then
		Duel.SendtoGrave(tc,REASON_COST)
		e:SetLabelObject(tc) -- 【核心】把这张被送墓的卡记录下来，供 Operation 提取
	end
end
function s.spfilter(c,e,tp)
	-- 7星以下的魔法师族·暗属性仪式怪兽
	return c:IsLevelBelow(7) and c:IsRace(RACE_SPELLCASTER) and c:IsAttribute(ATTRIBUTE_DARK)
		and c:IsType(TYPE_RITUAL) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 判定墓地是否还有合法苏生对象
		return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
		local tc=e:GetLabelObject() -- 提取出代价送墓的那只怪兽
		
		-- 判定：记录的怪兽在墓地且包含关联字段
		if tc and tc:IsLocation(LOCATION_GRAVE) and aux.IsCodeListed(tc,33344455) then
			local te = s.get_alice_effect(tc)
			
			-- 如果有标记好的效果，询问是否适用
			if te and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
				Duel.BreakEffect()
				local tg=te:GetTarget()
				local op=te:GetOperation()
				
				-- 把提出来的效果(te)当作环境传入，完美模拟该怪兽自己发动效果的处理过程
				if tg then tg(te,tp,eg,ep,ev,re,r,rp,1) end
				if op then op(te,tp,eg,ep,ev,re,r,rp) end
			end
		end
	end
end