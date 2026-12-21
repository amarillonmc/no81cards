--离子球衍生物
--①：只要这张卡在场上存在，自己1回合1次可以把速攻魔法·陷阱卡在盖放的回合发动。
--②：这张卡从场上离开时适用，可以从以下效果选择1个适用。
--    ●自己卡组最下面的卡在自己魔陷区盖放（不给对方确认，怪兽卡当作通常魔法卡盖放）。
--    ●用自身的方法进行1次怪兽的特殊召唤。
local s,id,o=GetID()
--「盖放回合发动」的许可本回合是否已经用过（多张离子球共享1次）
local USED_FLAG=65826099
function s.initial_effect(c)
	--① 盖放的回合就能发动速攻魔法/陷阱（两类共用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e1:SetDescription(aux.Stringid(id,4))
	e1:SetRange(LOCATION_MZONE+LOCATION_SZONE)
	e1:SetCountLimit(1,id)
	e1:SetTargetRange(LOCATION_SZONE,0)
	e1:SetCost(s.permcost)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e2:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
	e2:SetDescription(aux.Stringid(id,4))
	e2:SetRange(LOCATION_MZONE+LOCATION_SZONE)
	e2:SetCountLimit(1,id)
	e2:SetTargetRange(LOCATION_SZONE,0)
	e2:SetCost(s.permcost)
	c:RegisterEffect(e2)
	--记录：本回合已经用许可发动过盖放的速攻魔法·陷阱（引擎只检查许可的 count_limit 与 cost，
	--多张离子球时各自的 count 不会互通，所以额外用玩家 flag 兜住「1回合1次」）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE+LOCATION_SZONE)
	e3:SetOperation(s.userecop)
	c:RegisterEffect(e3)
	--② 离开场上时适用：二选一（也可以选「不适用」，不开连锁）
	s.reg_leave(c)
	s.cap_rule(c)
end
function s.permcost(e,tp)
	return Duel.GetFlagEffect(tp,USED_FLAG)==0
end
function s.userecop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFlagEffect(tp,USED_FLAG)~=0 then return end
	local rc=re:GetHandler()
	if not rc or rc:GetControler()~=tp then return end
	if not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
	if rc:GetLocation()~=LOCATION_SZONE then return end
	if not rc:IsStatus(STATUS_SET_TURN) then return end
	Duel.RegisterFlagEffect(tp,USED_FLAG,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
--② 选项● 用的「卡组最下面的卡」：内核卡组 list 的第 0 个位置就是最下面
--（field.cpp 里 SEQ_DECKBOTTOM 用 insert(begin()) 插到表头，再 reset_sequence 从 0 开始编号），
--所以 Lua 侧用 GetSequence() 最小的那张认出来
function s.bottomcard(tp)
	local bc,best=nil,nil
	for tc in aux.Next(Duel.GetMatchingGroup(nil,tp,LOCATION_DECK,0,nil)) do
		local seq=tc:GetSequence()
		if not best or seq<best then bc,best=tc,seq end
	end
	return bc
end
--自己空着的魔陷区序号（0-4），没有就返回 nil
function s.freeszone(tp)
	for i=0,4 do
		if Duel.CheckLocation(tp,LOCATION_SZONE,i) then return i end
	end
	return nil
end
--盖放时选择魔陷区位置的禁止掩码（SelectField 的 filter 是禁止掩码，0x201f 禁用怪兽区与场地）
function s.forbidmask(tp)
	local forbid=0x201f
	for tc in aux.Next(Duel.GetMatchingGroup(nil,tp,LOCATION_SZONE,0,nil)) do
		forbid=forbid|(1<<(8+tc:GetSequence()))
	end
	return forbid
end
--选项●能不能适用：卡组里还有卡、自己魔陷区有空位
function s.canbottom(tp)
	return s.freeszone(tp)~=nil and s.bottomcard(tp)~=nil
end
function s.scfilter(c)
	for _,st in pairs({0,SUMMON_TYPE_FUSION,SUMMON_TYPE_SYNCHRO,SUMMON_TYPE_XYZ,SUMMON_TYPE_LINK,SUMMON_TYPE_SPECIAL,SUMMON_VALUE_SELF}) do
		if c:IsSpecialSummonable(st) then return true end
	end
	return false
end
--② 本体：给「双重释放」这类外部效果复用时也从这里取
function s.leave_apply(tp,pc)
	local b1=s.canbottom(tp)
	local b2=Duel.IsExistingMatchingCard(s.scfilter,tp,0xff,0,1,nil)
	local list={}
	if b1 then list[#list+1]={aux.Stringid(id,1),1} end
	if b2 then list[#list+1]={aux.Stringid(id,2),2} end
	if #list==0 then return end
	list[#list+1]={aux.Stringid(id,3),0}
	local idx=0
	if #list==2 then
		idx=Duel.SelectOption(tp,list[1][1],list[2][1])
	else
		idx=Duel.SelectOption(tp,list[1][1],list[2][1],list[3][1])
	end
	local act=list[idx+1][2]
	if act==0 then return end
	Duel.Hint(HINT_CARD,0,id)
	if act==1 then
		local bc=s.bottomcard(tp)
		if not bc then return end
		local zone=Duel.SelectField(tp,1,LOCATION_SZONE,0,s.forbidmask(tp),id)
		if zone==0 then return end
		local seq=nil
		for i=0,4 do
			if (zone>>(8+i))&1==1 then seq=i break end
		end
		if not seq then return end
		--怪兽卡当作通常魔法卡盖放：内核在盖放时检查卡片自己的 EFFECT_MONSTER_SSET，
		--并把它的值写成 EFFECT_CHANGE_TYPE（官方「アーティファクト」的写法，operations.cpp 的 sset 第 0/3 步）
		if bc:IsType(TYPE_MONSTER) then
			local em=Effect.CreateEffect(bc)
			em:SetType(EFFECT_TYPE_SINGLE)
			em:SetCode(EFFECT_MONSTER_SSET)
			em:SetValue(TYPE_SPELL)
			bc:RegisterEffect(em)
		end
		--这里不能直接调 Duel.SSet：sset 的最后一个 step 会 adjust_all()，而本处理正跑在全局 ADJUST 里，
		--会再次调进 s.pendop 触发「recursive event trigger」。改成自己用 Duel.MoveToField 落点
		if Duel.MoveToField(bc,tp,tp,LOCATION_SZONE,POS_FACEDOWN,true,0x1<<seq) then
			bc:SetStatus(STATUS_SET_TURN,true)
			if bc:IsType(TYPE_MONSTER) then
				local ct=Effect.CreateEffect(bc)
				ct:SetType(EFFECT_TYPE_SINGLE)
				ct:SetCode(EFFECT_CHANGE_TYPE)
				ct:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				ct:SetReset(RESET_EVENT+0x1fe0000)
				ct:SetValue(TYPE_SPELL)
				bc:RegisterEffect(ct)
			end
		end
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sg=Duel.GetMatchingGroup(s.scfilter,tp,0xff,0,nil):Select(tp,1,1,nil)
		local sc=sg:GetFirst()
		if not sc then return end
		for _,st in pairs({0,SUMMON_TYPE_FUSION,SUMMON_TYPE_SYNCHRO,SUMMON_TYPE_XYZ,SUMMON_TYPE_LINK,SUMMON_TYPE_SPECIAL,SUMMON_VALUE_SELF}) do
			if sc:IsSpecialSummonable(st) then
				Duel.SpecialSummonRule(tp,sc,st)
				return
			end
		end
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
