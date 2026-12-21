--蓝色肥鱼的回响形态
--这张卡发动后里侧表示除外（效果处理完毕后的处理）。
--本次决斗中，以下效果适用：自己发动的魔法·陷阱卡的效果1回合1次尽可能额外重复1次适用。
local s,id,o=GetID()
function s.initial_effect(c)
	--卡的发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetOperation(s.actop)
	c:RegisterEffect(e1)
	--全局监视：被无效的连锁记录 + 魔陷发动效果解决后重放
	s.reg_watch()
end
--发动处理：先登记一份「适用中」标记（每张卡各一份，等于每回合可重复的次数池）
--然后自身里侧表示除外
function s.actop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local m=Effect.GlobalEffect()
	m:SetType(EFFECT_TYPE_FIELD)
	m:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	m:SetCode(id)
	m:SetTargetRange(1,0)
	Duel.RegisterEffect(m,tp)
	if c:IsRelateToEffect(e) then
		Duel.Remove(c,POS_FACEDOWN,REASON_EFFECT)
	end
end
function s.reg_watch()
	if _G.BLUEFISH_ECHO_WATCH then return end
	_G.BLUEFISH_ECHO_WATCH=true
	_G.BLUEFISH_ECHO_DISABLED=_G.BLUEFISH_ECHO_DISABLED or {}
	_G.BLUEFISH_ECHO_USED=_G.BLUEFISH_ECHO_USED or {}
	--效果被无效时会先发 EVENT_CHAIN_DISABLED（之后仍会发 CHAIN_SOLVED）→ 记下 chain_id
	local wd=Effect.GlobalEffect()
	wd:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	wd:SetCode(EVENT_CHAIN_DISABLED)
	wd:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	wd:SetOperation(s.disop)
	Duel.RegisterEffect(wd,0)
	--每个连锁环节解决后检查：魔陷卡发动的效果成功解决时，尽可能额外重复效果处理1次
	local ws=Effect.GlobalEffect()
	ws:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	ws:SetCode(EVENT_CHAIN_SOLVED)
	ws:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	ws:SetOperation(s.echoop)
	Duel.RegisterEffect(ws,0)
end
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local cid=Duel.GetChainInfo(ev,CHAININFO_CHAIN_ID)
	if cid then
		_G.BLUEFISH_ECHO_DISABLED[cid]=true
	end
end
--主处理：只对「魔法·陷阱卡的发动」生效；同一玩家的次数池按本回合已重复次数消耗
function s.echoop(e,tp,eg,ep,ev,re,r,rp)
	if _G.BLUEFISH_ECHO_RUNNING then return end
	local cid=Duel.GetChainInfo(ev,CHAININFO_CHAIN_ID)
	if cid and _G.BLUEFISH_ECHO_DISABLED[cid] then
		--原效果被无效：不重复，不消耗次数
		_G.BLUEFISH_ECHO_DISABLED[cid]=nil
		return
	end
	if not re or not re:IsHasType(EFFECT_TYPE_ACTIVATE) or not re:IsActiveType(TYPE_SPELL+TYPE_TRAP) then return end
	local h=re:GetHandler()
	if h:IsCode(id) then return end
	local p=ep
	local pool=#({Duel.IsPlayerAffectedByEffect(p,id)})
	if pool<=0 then return end
	local used=_G.BLUEFISH_ECHO_USED[p]
	if not used or used.turn~=Duel.GetTurnCount() then
		used={turn=Duel.GetTurnCount(),n=0}
		_G.BLUEFISH_ECHO_USED[p]=used
	end
	if used.n>=pool then return end
	--「尽可能」：先消耗次数，即使后续可行性判断不通过/重放跳过也不再退还
	used.n=used.n+1
	local te=re
	local tg=te:GetTarget()
	if tg and not tg(te,p,eg,ep,ev,re,r,rp,0) then return end
	Duel.Hint(HINT_CARD,0,id)
	_G.BLUEFISH_ECHO_RUNNING=true
	--重新进行对象选择（若原效果取对象）；连续效果内 get_chain(0) 是独立伪连锁，与原连锁隔离
	if tg then tg(te,p,eg,ep,ev,re,r,rp,1) end
	local op=te:GetOperation()
	if op then op(te,p,eg,ep,ev,re,r,rp) end
	_G.BLUEFISH_ECHO_RUNNING=false
end
