--电球衍生物
--①：自己·对方的结束阶段时适用，可以选和这张卡相同纵列的1张其他卡破坏。（不开连锁）
--②：这张卡从场上离开时适用，可以选场上1张卡送去墓地。
local s,id,o=GetID()
function s.initial_effect(c)
	--① 双方结束阶段：同纵列的1张其他卡破坏
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetRange(LOCATION_MZONE+LOCATION_SZONE)
	e1:SetCondition(s.descon)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	--② 离开场上时适用：可以选场上1张卡送去墓地（选0张即不适用，不开连锁）
	s.reg_leave(c)
	s.cap_rule(c)
end
function s.desfilter(c,tc)
	return c~=tc and c:IsDestructable()
end
--① 每张电球各自每个回合各适用1次（用卡自身记录回合数，不能用玩家 flag 否则多张合计1次）
local used={}
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_MZONE+LOCATION_SZONE) and c:IsFaceup()
		and used[c:GetFieldID()]~=Duel.GetTurnCount()
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_MZONE+LOCATION_SZONE) then return end
	--先记「本回合已适用」：同纵列没有其他卡时这次也算用掉，不会反复询问
	used[c:GetFieldID()]=Duel.GetTurnCount()
	local g=c:GetColumnGroup():Filter(s.desfilter,nil,c)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local sg=g:Select(tp,0,1,nil)
	local tc=sg:GetFirst()
	if tc then
		Duel.HintSelection(sg)
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
--② 本体：给「双重释放」这类外部效果复用时也从这里取
function s.leave_apply(tp,pc)
	local g=Duel.GetMatchingGroup(Card.IsAbleToGrave,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local sg=g:Select(tp,0,1,nil)
	local tc=sg:GetFirst()
	if tc then
		Duel.HintSelection(sg)
		Duel.SendtoGrave(tc,REASON_EFFECT)
	end
end
--② 全局监听：衍生物自己身上的效果在离场前会被 reset（ocgcore 的衍生物离场分支），
--所以用不带 handler 的全局效果在事件里筛「原本在场上、卡号是本衍生物」的卡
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
--按入场顺序把先入场的送去墓地。只在第一张衍生物进场时登记一次全局监视。
function s.cap_rule(c)
	if _G.BLUEFISH_CAPPING_REG then return end
	_G.BLUEFISH_CAPPING_REG=true
	--必须用全局效果：挂在卡上的 EVENT_ADJUST 效果会在阶段开始时被摆进连锁窗口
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
