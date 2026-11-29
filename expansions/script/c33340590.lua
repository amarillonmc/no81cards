local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,33344455,33340515)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e0:SetCondition(s.actcon)
	c:RegisterEffect(e0)

	-- ①：复制墓地通常陷阱并盖放
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	-- 与②效果共用限制：“1回合只能有1次使用其中任意1个”
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.cptg)
	e1:SetOperation(s.cpop)
	c:RegisterEffect(e1)

	-- ②：墓地除外，加攻及直接攻击
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetCost(aux.bfgcost)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
end

-- 记述卡名，方便 aux.IsCodeListed 检索

-- 【盖放发动条件】
function s.actfilter(c)
	return c:IsFaceup() and c:IsCode(33340515)
end
function s.actcon(e)
	-- 使用 e:GetHandlerPlayer() 获取真实控制权，比单纯的 tp 更稳固
	return Duel.IsExistingMatchingCard(s.actfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
end

-- 【效果①：复制及盖放】
function s.cpfilter(c)
	-- 检索通常陷阱、记述卡名、排除同名卡，且必须满足原始发动条件
	return c:GetType()==TYPE_TRAP and aux.IsCodeListed(c,33344455) and not c:IsCode(id)
		and c:CheckActivateEffect(true,true,false)~=nil
end
function s.cptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		local te=e:GetLabelObject()
		if not te then return false end
		local tg=te:GetTarget()
		return tg and tg(e,tp,eg,ep,ev,re,r,rp,0,chkc)
	end
	if chk==0 then return Duel.IsExistingTarget(s.cpfilter,tp,LOCATION_GRAVE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,s.cpfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	local tc=g:GetFirst()
	-- 提取原卡的发动效果
	local te,ceg,cep,cv,cre,cr,cp=tc:CheckActivateEffect(true,true,true)
	-- 清除此卡自身的对象绑定，避免与复制效果的 target 发生互相干扰
	Duel.ClearTargetCard()
	tc:CreateEffectRelation(e)
	local tg=te:GetTarget()
	if tg then tg(e,tp,ceg,cep,cv,cre,cr,cp,1) end
	te:SetLabelObject(e:GetLabelObject())
	e:SetLabelObject(te)
	Duel.ClearOperationInfo(0)
end
function s.cpop(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	if not te then return end
	e:SetLabelObject(te:GetLabelObject())
	local op=te:GetOperation()
	if op then op(e,tp,eg,ep,ev,re,r,rp) end
	
	local tc=nil
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_GRAVE,0,nil)
	for gc in aux.Next(g) do
		if gc:IsRelateToEffect(e) then tc=gc break end
	end
	
	-- 如果目标卡结算时还在墓地，注册结束阶段的盖放延迟效果
	if tc then
		local c=e:GetHandler()
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetLabelObject(tc)
		e1:SetCondition(s.setcon)
		e1:SetOperation(s.setop)
		-- 使用 ep（效果发动者）绑定注册效果，防止多方连锁转移操作权导致的结算异常
		Duel.RegisterEffect(e1,ep)
		tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	end
end
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	return tc:GetFlagEffect(id)>0
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 将其在自己场上盖放
	Duel.SSet(tp,tc)
end

-- 【效果②：墓地起效强化】
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.efftg)
	e1:SetValue(1350)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_DIRECT_ATTACK)
	Duel.RegisterEffect(e2,tp)
end
function s.efftg(e,c)
	-- 摒弃 card.ismonster，严格采用 ISTYPE(TYPE_MONSTER) 对应的 Lua 判定方式防出错
	return c:IsCode(33344455) and c:IsType(TYPE_MONSTER)
end