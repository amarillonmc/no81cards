--魔装·织命
--卡名：(未指定，暂定)
--Card ID: 33344456 (Placeholder)
local s,id=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,33344455)
	--Effect 1: Activate
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_DRAW_PHASE+TIMING_END_PHASE+TIMINGS_CHECK_MONSTER+TIMING_BATTLE_START)
	e1:SetTarget(s.target)
	e1:SetCountLimit(1,id)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	
	--Act in Set Turn
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e0:SetCondition(s.actcon)
	c:RegisterEffect(e0)

	--Effect 2: GY Effect
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.gycost)
	e2:SetTarget(s.target)
	e2:SetOperation(s.activate)
	c:RegisterEffect(e2)

	--Effect 3: Banished Trigger
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_REMOVE)
	e3:SetOperation(s.banop)
	c:RegisterEffect(e3)
end

--Check for "再绽的蓝翠雀" (33344455)
function s.actfilter(c)
	return c:IsFaceup() and c:IsCode(33344455)
end
function s.actcon(e)
	return Duel.IsExistingMatchingCard(s.actfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end

--Filters for Options
function s.opt1filter(c)
	return c:IsFaceup()
end

--选项2过滤：只要该卡所在的纵列有卡
function s.opt2filter(c)
	local g=c:GetColumnGroup()
g:AddCard(c) 
			
	return g and g:GetCount()>0
end

function s.opt3filter(c)
	return c:IsFaceup() and not c:IsDisabled()
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	--检查全局Flag，Flag存在代表该选项被封印
	local b1=Duel.GetFlagEffect(0,id)==0 and Duel.IsExistingMatchingCard(s.opt1filter,tp,0,LOCATION_MZONE,1,nil)
	local b2=Duel.GetFlagEffect(0,id+1)==0 and Duel.IsExistingMatchingCard(s.opt2filter,tp,0,LOCATION_ONFIELD,1,nil)
	local b3=Duel.GetFlagEffect(0,id+2)==0 and Duel.IsExistingMatchingCard(s.opt3filter,tp,0,LOCATION_ONFIELD,1,nil)

	if chk==0 then return b1 or b2 or b3 end

	local ops={}
	local opval={}
	local off=1
	
	--构建动态列表
	if b1 then
		ops[off]=aux.Stringid(id,3) -- "怪兽变0/不能作为素材"
		opval[off]=0
		off=off+1
	end
	if b2 then
		ops[off]=aux.Stringid(id,4) -- "纵列破坏"
		opval[off]=1
		off=off+1
	end
	if b3 then
		ops[off]=aux.Stringid(id,5) -- "效果无效"
		opval[off]=2
		off=off+1
	end

	--让玩家选择
	local op=Duel.SelectOption(tp,table.unpack(ops))
	local sel=opval[op+1] -- 获取真实的选项ID (0, 1, 2)
	e:SetLabel(sel)

	--设置Category提示
	if sel==0 then
		e:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	elseif sel==1 then
		e:SetCategory(CATEGORY_DESTROY)
	elseif sel==2 then
		e:SetCategory(CATEGORY_DISABLE)
	end
end

--核心Operation逻辑

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	
	--处理效果①：如果是盖放回合发动，离场除外
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) and c:IsStatus(STATUS_SET_TURN) and c:IsRelateToEffect(e) then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1)
	end

	local sel=e:GetLabel()
	
	--选项1：数值变0+封锁素材
	if sel==0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
		local g=Duel.SelectMatchingCard(tp,s.opt1filter,tp,0,LOCATION_MZONE,1,1,nil)
		local tc=g:GetFirst()
		if tc then
			Duel.HintSelection(g)
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_SET_ATTACK_FINAL)
			e1:SetValue(0)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
			tc:RegisterEffect(e2)
			local e3=e1:Clone()
			e3:SetCode(EFFECT_UNRELEASABLE_SUM)
e3:SetValue(1)
			tc:RegisterEffect(e3)
			
			local e4=e1:Clone()
			e4:SetCode(EFFECT_UNRELEASABLE_NONSUM)
e4:SetValue(1)
			tc:RegisterEffect(e4)
			local e5=e1:Clone()
			e5:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
e5:SetValue(1)
			tc:RegisterEffect(e5)
			e5:SetValue(s.fuslimit)
			local e6=e1:Clone()
			e6:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
e6:SetValue(1)
			tc:RegisterEffect(e6)
			local e7=e1:Clone()
			e7:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
e7:SetValue(1)
			tc:RegisterEffect(e7)
			local e8=e1:Clone()
e8:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
e8:SetValue(1)
			tc:RegisterEffect(e8)
		end

	--选项2：纵列破坏（已修正）
	elseif sel==1 then
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,6)) -- "选择纵列基准卡"
		--选对方场上一张卡来确定纵列
		local g=Duel.SelectMatchingCard(tp,s.opt2filter,tp,0,LOCATION_ONFIELD,1,1,nil)
		local tc=g:GetFirst()
		if tc then
			--GetColumnGroup不包含tc自身，所以需要手动添加
			local cg=tc:GetColumnGroup()
			cg:AddCard(tc) 
			
			--过滤：只保留对方控制的卡 (Controler == 1-tp)
			local dg=cg:Filter(Card.IsControler,nil,1-tp)
			
			if #dg>0 then
				Duel.Destroy(dg,REASON_EFFECT)
			end
		end

	--选项3：无效
	elseif sel==2 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_NEGATE)
		local g=Duel.SelectMatchingCard(tp,s.opt3filter,tp,0,LOCATION_ONFIELD,1,1,nil)
		local tc=g:GetFirst()
		if tc then
			Duel.HintSelection(g)
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			tc:RegisterEffect(e2)
		end
	end
end
--效果② Cost
function s.cfilter(c)
	return c:IsRace(RACE_SPELLCASTER) and c:IsAbleToGraveAsCost()
end
function s.gycost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost()
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end
function s.fuslimit(e,c,sumtype)
	return sumtype==SUMMON_TYPE_FUSION
end
--效果③：被除外时封印效果
function s.banop(e,tp,eg,ep,ev,re,r,rp)
	local ops={}
	local opval={}
	local off=1
	
	--检查选项1是否已被封印 (Flag id)
	if Duel.GetFlagEffect(0,id)==0 then
		ops[off]=aux.Stringid(id,3)
		opval[off]=0
		off=off+1
	end
	
	--检查选项2是否已被封印 (Flag id+1)
	if Duel.GetFlagEffect(0,id+1)==0 then
		ops[off]=aux.Stringid(id,4)
		opval[off]=1
		off=off+1
	end
	
	--检查选项3是否已被封印 (Flag id+2)
	if Duel.GetFlagEffect(0,id+2)==0 then
		ops[off]=aux.Stringid(id,5)
		opval[off]=2
		off=off+1
	end

	--如果所有选项都被封印了，直接返回
	if off==1 then return end

	--选择要封印的选项
	local op=Duel.SelectOption(tp,table.unpack(ops))
	local sel=opval[op+1] -- 获取真实的选项ID (0, 1, 2)

	--注册Flag，永久封印
	Duel.RegisterFlagEffect(0,id+sel,0,0,1)
	Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(id,sel+3))
end