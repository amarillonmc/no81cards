--蓝色肥鱼的缓冲
--规则效果：手卡的这张卡持续公开；魔法与陷阱区域里侧表示的这张卡变成表侧表示。
--①：双方为让卡的效果发动而支付基本分·受到伤害·把卡的效果发动的场合，若只有自己基本分为0，
--  可以把手卡的这张卡在自己的魔法与陷阱区域表侧表示放置，或把魔法与陷阱区域的这张卡送去墓地，让自己基本分变成1。
--②：手卡·场上的这张卡因对方从手卡·场上离开时适用。下次的自己抽卡阶段的通常抽卡数量+1。
local s,id,o=GetID()
function s.initial_effect(c)
	--卡的发动入口（永续魔法，本身没有额外处理）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	--规则：手卡持续公开
	local ep=Effect.CreateEffect(c)
	ep:SetType(EFFECT_TYPE_SINGLE)
	ep:SetCode(EFFECT_PUBLIC)
	c:RegisterEffect(ep)
	--规则：魔陷区里侧表示的这张卡变成表侧表示（全局规则监视）
	s.reg_watch()
	--② 这张卡从手卡·场上因对方离开时适用（卡自身效果，不用全局监测）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_MOVE)
	e4:SetOperation(s.moveop)
	c:RegisterEffect(e4)
	--① 基本分变为0时的保护：支付LP·受到伤害·效果处理解决后都检查一次
	--  参考「源于黑影」：FIELD+CONTINUOUS，Range 含手卡与魔陷区，三个事件共享同一套条件/处理
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PAY_LPCOST)
	e1:SetRange(LOCATION_HAND+LOCATION_SZONE)
	e1:SetCondition(s.lpcon)
	e1:SetOperation(s.lpop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_DAMAGE)
	c:RegisterEffect(e2)
	local e3=e1:Clone()
	e3:SetCode(EVENT_CHAIN_SOLVED)
	c:RegisterEffect(e3)
end
--手卡表侧放置时禁止选已占用区域与场地（SelectField 的 filter 是禁止掩码）
function s.forbidmask(tp)
	local forbid=0x201f
	for tc in aux.Next(Duel.GetMatchingGroup(nil,tp,LOCATION_SZONE,0,nil)) do
		forbid=forbid|(1<<(8+tc:GetSequence()))
	end
	return forbid
end
--全局规则监视：EVENT_ADJUST 做「里侧->表侧」规则
function s.reg_watch()
	if _G.BLUEFISH_BUFFER_WATCH then return end
	_G.BLUEFISH_BUFFER_WATCH=true
	local ef=Effect.GlobalEffect()
	ef:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	ef:SetCode(EVENT_ADJUST)
	ef:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	ef:SetOperation(s.flipop)
	Duel.RegisterEffect(ef,0)
end
function s.flipfilter(c)
	return c:IsCode(id) and c:IsLocation(LOCATION_SZONE) and c:IsFacedown()
end
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	if _G.BLUEFISH_BUFFER_FLIP then return end
	local g=Duel.GetMatchingGroup(s.flipfilter,0,LOCATION_SZONE,LOCATION_SZONE,nil)
	if g:GetCount()==0 then return end
	_G.BLUEFISH_BUFFER_FLIP=true
	Duel.Hint(HINT_CARD,0,id)
	--SZONE 里侧(POS_FACEDOWN=0xa) -> POS_FACEUP 走 ad 参数；SZONE 不发 EVENT_FLIP
	Duel.ChangePosition(g,POS_FACEUP)
	_G.BLUEFISH_BUFFER_FLIP=false
end
--① 条件：只有自己基本分为0；手卡时魔陷区要有空位，场上时要表侧且能送墓
function s.lpcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLP(tp)>0 or Duel.GetLP(1-tp)==0 then return false end
	if c:IsLocation(LOCATION_HAND) then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
	end
	return c:IsLocation(LOCATION_SZONE) and c:IsFaceup() and c:IsAbleToGrave()
end
--① 处理：问是否使用；手卡表侧放置（不算发动），场上送墓；成功则 LP 变 1（不开连锁）
function s.lpop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLP(tp)>0 or Duel.GetLP(1-tp)==0 then return end
	local loc=c:GetLocation()
	if loc==LOCATION_HAND then
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	elseif not (loc==LOCATION_SZONE and c:IsFaceup() and c:IsAbleToGrave()) then
		return
	end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
	Duel.Hint(HINT_CARD,0,id)
	local ok=false
	if loc==LOCATION_HAND then
		local zone=Duel.SelectField(tp,1,LOCATION_SZONE,0,s.forbidmask(tp),id)
		if zone~=0 then
			local seq=0
			for i=0,4 do
				if (zone>>(8+i))&1==1 then seq=i break end
			end
			--直接表侧放置，不算卡的发动；-TURN_SET 使这次放置不被当作盖放
			ok=Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true,0x1<<seq)
		end
	else
		ok=Duel.SendtoGrave(c,REASON_EFFECT)>0
	end
	if ok then
		Duel.SetLP(tp,1)
	end
end
--② 卡自身 EVENT_MOVE 效果：因对方（reason_player==对方）从自己手卡·场上离开
function s.moveop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler()
	if not tc or not tc:IsCode(id) then return end
	local owner=tc:GetOwner()
	local left=tc:IsPreviousLocation(LOCATION_HAND) and not tc:IsLocation(LOCATION_HAND)
		or tc:IsPreviousLocation(LOCATION_ONFIELD) and not tc:IsLocation(LOCATION_ONFIELD)
	if left and tc:GetPreviousControler()==owner and rp==1-owner then
		s.add_draw_count(owner)
	end
end
--② 给离开的那张卡的控制者注册「下次自己抽卡阶段通常抽卡数+1」（参考平心静气，先攻第1回合特判）
function s.add_draw_count(p)
	local dt=Duel.GetDrawCount(p)
	if Duel.GetTurnCount()==1 then
		dt=1
		local eset={Duel.IsPlayerAffectedByEffect(p,EFFECT_DRAW_COUNT)}
		for _,te in pairs(eset) do
			if te:GetValue()>dt then dt=te:GetValue() end
		end
		for _,te in pairs(eset) do
			if te:GetValue()==0 then dt=0 end
		end
	end
	local cnt=1
	if Duel.GetTurnPlayer()==p and Duel.GetCurrentPhase()==PHASE_DRAW then cnt=2 end
	local e1=Effect.GlobalEffect()
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_DRAW_COUNT)
	e1:SetTargetRange(1,0)
	e1:SetValue(dt+1)
	e1:SetReset(RESET_PHASE+PHASE_DRAW+RESET_SELF_TURN,cnt)
	Duel.RegisterEffect(e1,p)
end
