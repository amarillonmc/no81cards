--玻璃球衍生物
--①：自己·对方的结束阶段时适用，可以选双方额外卡组（表侧）·墓地·除外状态的1张卡回到卡组。
--②：这张卡从场上离开时适用，可以选双方额外卡组（表侧）·墓地·除外状态的最多3张卡回到卡组。
local s,id,o=GetID()
function s.initial_effect(c)
	--① 双方结束阶段时：回卡组1张（选0张即不适用，不开连锁）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetRange(LOCATION_MZONE+LOCATION_SZONE)
	e1:SetCondition(s.retcon1)
	e1:SetOperation(s.retop1)
	c:RegisterEffect(e1)
	--② 离开场上时适用：可以选最多3张回卡组（选0张即不适用，不开连锁）
	s.reg_leave(c)
	s.cap_rule(c)
end
--额外卡组只认表侧卡
function s.deckfilter(c)
	return c:IsAbleToDeck() and (not c:IsLocation(LOCATION_EXTRA) or c:IsFaceup())
end
function s.getgroup(tp)
	return Duel.GetMatchingGroup(s.deckfilter,tp,LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED,nil)
end
--① 每张玻璃球各自每个回合各适用1次（用卡自身记录回合数，不能用玩家 flag 否则全场合计1次）
local used={}
function s.retcon1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_MZONE+LOCATION_SZONE) or not c:IsFaceup() then return false end
	if used[c:GetFieldID()]==Duel.GetTurnCount() then return false end
	return s.getgroup(tp):GetCount()>0
end
function s.retop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_MZONE+LOCATION_SZONE) then return end
	--先记「本回合已适用」，选0张也算用掉这次
	used[c:GetFieldID()]=Duel.GetTurnCount()
	local g=s.getgroup(tp)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=g:Select(tp,0,1,nil)
	if sg:GetCount()==0 then return end
	Duel.HintSelection(sg)
	Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
--② 本体：给「双重释放」这类外部效果复用时也从这里取
function s.leave_apply(tp,pc)
	if not pc then return end
	local g=s.getgroup(tp)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=g:Select(tp,0,math.min(3,g:GetCount()),nil)
	if sg:GetCount()==0 then return end
	Duel.HintSelection(sg)
	Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
--② 全局监听：衍生物自己身上的效果在离场前会被 reset（ocgcore 的衍生物离场分支），
--所以用不带 handler 的全局效果在事件里筛「原本在场上、卡号是这些衍生物」的卡。
--注意：整副牌里只允许注册一份这个监视，否则同一张衍生物离场会被处理两次
--（五个衍生物脚本共用 _G.BLUEFISH_LEAVE_WATCH.registered 这个开关）
function s.reg_leave(c)
	_G.BLUEFISH_LEAVE_WATCH=_G.BLUEFISH_LEAVE_WATCH or {}
	_G.BLUEFISH_LEAVE_WATCH[id]=true
	if _G.BLUEFISH_LEAVE_WATCH.registered then return end
	_G.BLUEFISH_LEAVE_WATCH.registered=true
	_G.BLUEFISH_PENDING=_G.BLUEFISH_PENDING or {}
	--离场事件里只记账：在事件处理中直接送墓/破坏会被内核判为 recursive event trigger
	local gw=Effect.GlobalEffect()
	gw:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	gw:SetCode(EVENT_LEAVE_FIELD)
	gw:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	gw:SetOperation(s.leavewatch)
	Duel.RegisterEffect(gw,0)
	--记账后在紧接着的 ADJUST（不开连锁）里统一处理：这里选卡、送墓都不会被判成事件递归
	local gp=Effect.GlobalEffect()
	gp:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	gp:SetCode(EVENT_ADJUST)
	gp:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	gp:SetOperation(s.pendop)
	Duel.RegisterEffect(gp,0)
end
function s.leavewatch(e,tp,eg,ep,ev,re,r,rp)
	if not eg then return end
	for tc in aux.Next(eg) do
		if tc:IsPreviousLocation(LOCATION_ONFIELD) and _G.BLUEFISH_LEAVE and _G.BLUEFISH_LEAVE[tc:GetCode()] then
			_G.BLUEFISH_PENDING[#_G.BLUEFISH_PENDING+1]={code=tc:GetCode(),tp=tc:GetPreviousControler(),card=tc}
		end
	end
end
function s.pendop(e,tp,eg,ep,ev,re,r,rp)
	if not _G.BLUEFISH_PENDING or _G.BLUEFISH_DRAINING or #_G.BLUEFISH_PENDING==0 then return end
	--这里的选卡/选位置/特殊召唤会 yield；期间内核执行别的处理时可能再次触发 EVENT_ADJUST，
	--若又调用同一个效果就会报「recursive event trigger detected」。所以先把当前监听效果摘掉，
	--再挂一个新的同款监听（新 effect 的 operation 引用不同）；真正重入时 _G.BLUEFISH_DRAINING 为真直接返回
	e:Reset()
	local ne=Effect.GlobalEffect()
	ne:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	ne:SetCode(EVENT_ADJUST)
	ne:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	ne:SetOperation(s.pendop)
	Duel.RegisterEffect(ne,0)
	_G.BLUEFISH_DRAINING=true
	while #_G.BLUEFISH_PENDING>0 do
		local item=_G.BLUEFISH_PENDING[1]
		table.remove(_G.BLUEFISH_PENDING,1)
		local mod=_G.BLUEFISH_LEAVE[item.code]
		if mod and mod.leave_apply then
			mod.leave_apply(item.tp,item.card)
		end
	end
	_G.BLUEFISH_DRAINING=false
end
--衍生物数量上限规则（见卡面 # 注释）：自己场上这5种衍生物超过 3（「扩容」适用中 5）张时，
--按入场顺序把先入场的送去墓地。必须用全局效果：挂在卡上的 EVENT_ADJUST 效果会被摆进连锁窗口
function s.cap_rule(c)
	if _G.BLUEFISH_CAPPING_REG then return end
	_G.BLUEFISH_CAPPING_REG=true
	local e=Effect.GlobalEffect()
	e:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e:SetCode(EVENT_ADJUST)
	e:SetOperation(s.capop)
	Duel.RegisterEffect(e,0)
end
function s.capfilter(c,tp)
	return c:GetControler()==tp and (c:IsCode(65826000) or c:IsCode(65826005) or c:IsCode(65826010)
		or c:IsCode(65826015) or c:IsCode(65826020))
end
function s.capop(e,tp,eg,ep,ev,re,r,rp)
	if _G.BLUEFISH_CAPPING then return end
	_G.BLUEFISH_CAPPING=true
	for p=0,1 do
		--上限：基础3 +「扩容」每张+2 -「暴涨」每张-1（暂定无上下限，最低0）
		local cap=3+2*#({Duel.IsPlayerAffectedByEffect(p,65826040)})-#({Duel.IsPlayerAffectedByEffect(p,65826075)})
		if cap<0 then cap=0 end
		local g=Duel.GetMatchingGroup(s.capfilter,p,LOCATION_ONFIELD,LOCATION_ONFIELD,nil,p)
		local n=g:GetCount()
		if n>cap then
			local list={}
			for tc in aux.Next(g) do list[#list+1]=tc end
			table.sort(list,function(a,b) return a:GetFieldID()<b:GetFieldID() end)
			for i=1,n-cap do
				Duel.SendtoGrave(list[i],REASON_RULE)
			end
		end
	end
	_G.BLUEFISH_CAPPING=false
end

--「双重释放」要额外重复1次离场效果时从这里取本体
_G.BLUEFISH_LEAVE=_G.BLUEFISH_LEAVE or {}
_G.BLUEFISH_LEAVE[id]=s
