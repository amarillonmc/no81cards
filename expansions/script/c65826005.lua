--冰球衍生物
--①：和这张卡相邻的卡以及和这张卡相同纵列的自己的卡不会被效果破坏。
--②：这张卡从场上离开时适用，原本和这张卡相邻的卡以及和这张卡相同纵列的自己的卡直到回合结束时不受对方的效果影响。
local s,id,o=GetID()
function s.initial_effect(c)
	--① 相邻·同纵列的自己卡不会被效果破坏（时适用，不开连锁）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e1:SetRange(LOCATION_MZONE+LOCATION_SZONE)
	e1:SetTargetRange(LOCATION_ONFIELD,0)
	e1:SetTarget(s.protfilter)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	--② 离开场上时适用：原本相邻·同纵列的自己卡这回合不受对方效果影响（不开连锁）
	s.reg_leave(c)
	s.cap_rule(c)
end
--纵列：自己 seq 就是列，对手是镜像列（seq0 在最右）
function s.col(p,seq)
	if p==0 then return seq end
	return 4-seq
end
--① 保护对象：和这张卡相邻的自己的卡 + 同纵列的自己的卡
function s.protfilter(e,c)
	local tc=e:GetHandler()
	if not tc:IsLocation(LOCATION_ONFIELD) then return false end
	if c==tc then return true end
	local tp=tc:GetControler()
	if c:GetControler()~=tp then return false end
	if c:GetColumnGroup():IsContains(tc) then return true end
	return c:GetLocation()==tc:GetLocation() and math.abs(c:GetSequence()-tc:GetSequence())==1
end
--② 对象：用离场前的位置判定
function s.immfilter(c,tp,pl,cl,cs)
	if c:GetControler()~=tp then return false end
	if s.col(c:GetControler(),c:GetSequence())==s.col(pl,cs) then return true end
	return c:GetLocation()==cl and math.abs(c:GetSequence()-cs)==1
end
function s.immval(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer()
end
--② 本体：给「双重释放」这类外部效果复用时也从这里取
function s.leave_apply(tp,pc)
	if not pc then return end
	local pl,cl,cs=pc:GetPreviousControler(),pc:GetPreviousLocation(),pc:GetPreviousSequence()
	local g=Duel.GetMatchingGroup(s.immfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil,tp,pl,cl,cs)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_CARD,0,id)
	for tc in aux.Next(g) do
		local e1=Effect.CreateEffect(tc)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_IMMUNE_EFFECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(s.immval)
		tc:RegisterEffect(e1)
	end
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
