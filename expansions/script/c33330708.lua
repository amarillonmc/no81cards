--残霞朝彩
--c33330708
local s,id,o=GetID()
--33330700：33330711 ② 赋予的「墓地发动的效果变成对方回合也能发动」标记
s.GRANT=33330700
function s.initial_effect(c)
	--①：手卡起动，把包含这张卡的怪兽当作同调素材除外，把1只「残霞」同调怪兽同调召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.syntg)
	e1:SetOperation(s.synop)
	c:RegisterEffect(e1)
	--②：从卡组把1只「残霞」怪兽除外，墓地的这张卡回到手卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+10000)
	e2:SetCondition(s.con2)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
	--②（获得 33330700 授权时，自动变成对方回合也能发动的2速效果）
	--客户端提示文案用 strings[6]，与起动效果的 strings[1] 区分开
	local e3=e2:Clone()
	e3:SetDescription(aux.Stringid(id,6))
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(0,TIMING_MAIN_END)
	e3:SetCondition(s.qcon2)
	c:RegisterEffect(e3)
	--送墓当回合不能发动②
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetOperation(s.regop)
	c:RegisterEffect(e4)
end
function s.synfilter(c,e,tp)
	return c:IsSetCard(0x555) and c:IsType(TYPE_SYNCHRO)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
--素材单卡条件：调整以外的手卡·场上怪兽（场上的必须表侧，符合同调素材规则）
function s.synmatfilter(c)
	return c:IsType(TYPE_MONSTER) and not c:IsType(TYPE_TUNER) and c:IsAbleToRemove()
		and (c:IsLocation(LOCATION_HAND) or c:IsFaceup())
end
--GetFieldID 兜底：把卡映射成 Lua 表的键
function s.cid(c)
	if Card.GetFieldID then return c:GetFieldID() end
	return c:GetCode()*65536+c:GetSequence()
end
--Group → Lua 数组（一次性快照；之后只操作数组，绝不在迭代 Group 时改动它）
function s.tolist(g)
	local t={}
	local x=g:GetFirst()
	while x do
		t[#t+1]=x
		x=g:GetNext()
	end
	return t
end
--素材贡献值：等级
function s.matval(c)
	return c:GetLevel()
end
--纯 Lua 0/1 背包：vals 中是否存在若干项，等级合计恰好等于 target
function s.cansum(vals,target)
	if target==0 then return true end
	if target<0 then return false end
	local dp={[0]=true}
	for i=1,#vals do
		local v=vals[i]
		if v>0 and v<=target then
			local keys={}
			for k in pairs(dp) do keys[#keys+1]=k end
			for j=1,#keys do
				local nk=keys[j]+v
				if nk<=target then dp[nk]=true end
			end
		end
	end
	return dp[target]==true
end
function s.delpool(t,c)
	for i=1,#t do
		if t[i]==c then table.remove(t,i) return end
	end
end
--目标怪自身的素材文本（严格校验）：卡片代码 → 条件
--33330717 残霞流彩 极光：「残霞」调整+调整以外的怪兽1只以上
s.synreq={
	[33330717]={
		maxtuner=1,		  -- 恰好1只调整（即这张卡自身）
		tunerset=0x555,	  -- 该调整必须是「残霞」调整
		minother=1,		  -- 调整以外的怪兽至少1只
	},
}
--严格校验：等级合计必须等于同调怪兽等级 + 恰好1只调整 + 目标怪自身素材文本
function s.synvalid(tc,sg)
	if not tc or not tc:IsType(TYPE_SYNCHRO) then return false end
	local sum=0
	local tuners={}
	local others=0
	local x=sg:GetFirst()
	while x do
		if not x:IsType(TYPE_MONSTER) then return false end
		if not (x:IsLocation(LOCATION_HAND) or x:IsFaceup()) then return false end
		if not x:IsAbleToRemove() then return false end
		sum=sum+x:GetLevel()
		if x:IsType(TYPE_TUNER) then
			tuners[#tuners+1]=x
		else
			others=others+1
		end
		x=sg:GetNext()
	end
	if sum~=tc:GetLevel() then return false end
	if #tuners~=1 then return false end
	local req=s.synreq[tc:GetCode()]
	if req then
		if req.maxtuner and #tuners>req.maxtuner then return false end
		if req.tunerset and not tuners[1]:IsSetCard(req.tunerset) then return false end
		if req.minother and others<req.minother then return false end
	end
	return true
end
--这张卡(c：调整)与池子(pool：数组，不含 c 且已排除调整)能否凑出符合该同调怪兽素材文本的素材组
function s.synable(tc,pool,c)
	local need=tc:GetLevel()-c:GetLevel()
	if need<=0 then return false end
	local req=s.synreq[tc:GetCode()]
	if req then
		if not c:IsType(TYPE_TUNER) then return false end
		if req.tunerset and not c:IsSetCard(req.tunerset) then return false end
		if req.minother and req.minother>0 and need<1 then return false end
	end
	local vals={}
	for i=1,#pool do vals[#vals+1]=pool[i]:GetLevel() end
	return s.cansum(vals,need)
end
function s.syncheck(e,tp)
	local c=e:GetHandler()
	if not c:IsAbleToRemove() then return false end
	local g=Duel.GetMatchingGroup(s.synfilter,tp,LOCATION_EXTRA,0,nil,e,tp)
	local pool=s.tolist(Duel.GetMatchingGroup(s.synmatfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,c))
	local tc=g:GetFirst()
	while tc do
		if s.synable(tc,pool,c) then return true end
		tc=g:GetNext()
	end
	return false
end
function s.syntg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return s.syncheck(e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND+LOCATION_MZONE)
end
function s.synop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsAbleToRemove() then return end
	local g=Duel.GetMatchingGroup(s.synfilter,tp,LOCATION_EXTRA,0,nil,e,tp)
	local pool=s.tolist(Duel.GetMatchingGroup(s.synmatfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,c))
	--只能选择「素材能凑齐、且符合该怪兽自身素材文本」的同调怪兽
	local ok={}
	local x=g:GetFirst()
	while x do
		if s.synable(x,pool,c) then ok[s.cid(x)]=true end
		x=g:GetNext()
	end
	local tf=function(fc) return ok[s.cid(fc)]==true end
	if not Duel.IsExistingMatchingCard(tf,tp,LOCATION_EXTRA,0,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=Duel.SelectMatchingCard(tp,tf,tp,LOCATION_EXTRA,0,1,1,nil):GetFirst()
	if not tc then return end
	--逐张选择素材：每一步都只允许选「选完后剩下的池子仍能凑齐」的卡
	local sg=Group.FromCards(c)
	local rest=tc:GetLevel()-c:GetLevel()
	while rest>0 do
		local cand={}
		for i=1,#pool do
			local px=pool[i]
			local v=s.matval(px)
			if v>0 and v<=rest then
				local vals={}
				for j=1,#pool do
					if j~=i then vals[#vals+1]=s.matval(pool[j]) end
				end
				if s.cansum(vals,rest-v) then cand[s.cid(px)]=true end
			end
		end
		local f=function(fc) return cand[s.cid(fc)]==true and s.synmatfilter(fc) end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local sc=Duel.SelectMatchingCard(tp,f,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil):GetFirst()
		if not sc then return end
		sg:AddCard(sc)
		s.delpool(pool,sc)
		rest=rest-s.matval(sc)
	end
	--最终严格校验（素材文本 + 等级合计 + 素材单卡条件）
	if not s.synvalid(tc,sg) then return end
	if Duel.Remove(sg,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_SYNCHRO)~=sg:GetCount() then return end
	if Duel.GetLocationCountFromEx(tp,tp,nil,tc)<=0 then return end
	if not tc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false) then return end
	Duel.SpecialSummon(tc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)
	--这个效果发动的回合，自己不能把除外的卡的效果发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(1,0)
	e1:SetValue(s.acfilter)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.acfilter(e,re,tp)
	return re:GetHandler():IsLocation(LOCATION_REMOVED)
end
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(id+2,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
--原位起动效果：未获授权时才可用（避免与2速副本出现两个选项）
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:GetFlagEffect(id+2)==0 and c:GetFlagEffect(s.GRANT)==0
end
--2速副本：仅获授权时可用
function s.qcon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:GetFlagEffect(id+2)==0 and c:GetFlagEffect(s.GRANT)>0
end
function s.costfilter(c)
	return c:IsSetCard(0x555) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_DECK,0,1,1,nil)
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToHand() end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,0,LOCATION_GRAVE)
end
function s.exccfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x555) and c:IsType(TYPE_MONSTER)
end
function s.excount(tp)
	return Duel.GetMatchingGroup(s.exccfilter,tp,LOCATION_REMOVED,0,nil):GetClassCount(Card.GetCode)
end
--额外卡组怪兽可否回额外（兼容没有 Card.IsAbleToExtra 的 lib）
function s.abletoextra(c)
	if Card.IsAbleToExtra then return c:IsAbleToExtra() end
	return c:IsAbleToDeck()
end
function s.bfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SYNCHRO) and s.abletoextra(c)
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.IsExistingMatchingCard(s.bfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) and Duel.SendtoHand(c,nil,REASON_EFFECT)>0 then
		--回到手卡后给对方确认
		Duel.ConfirmCards(1-tp,c)
		if s.excount(tp)>=7 and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
			Duel.BreakEffect()
			local g=Duel.GetMatchingGroup(s.bfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
			if #g>0 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
		end
	end
end
