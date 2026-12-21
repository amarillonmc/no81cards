--残霞夜彩
--c33330709
local s,id,o=GetID()
--33330700：33330711 ② 赋予的「墓地发动的效果变成对方回合也能发动」标记
s.GRANT=33330700
function s.initial_effect(c)
	--①：手卡起动，把包含这张卡的怪兽当作超量素材，把1只「残霞」超量怪兽超量召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.xyztg)
	e1:SetOperation(s.xyzop)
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
function s.xyzfilter(c,e,tp)
	return c:IsSetCard(0x555) and c:IsType(TYPE_XYZ)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
--素材单卡条件：等级与目标阶级相同的怪兽（超量素材允许里侧，规则上无表侧要求）
function s.xyzmatfilter(c,lv)
	return c:IsType(TYPE_MONSTER) and c:GetLevel()==lv and (c:IsFaceup() or c:IsLocation(LOCATION_HAND))
end
--GetFieldID 兜底：把卡映射成 Lua 表的键
function s.cid(c)
	if Card.GetFieldID then return c:GetFieldID() end
	return c:GetCode()*65536+c:GetSequence()
end
--目标怪自身的素材文本（严格校验）：卡片代码 → 条件
--33330713 残霞幻彩 夜辉云：包含「残霞」怪兽的4星怪兽×2
s.xyzreq={
	[33330713]={count=2,level=4,must_set=0x555},
}
--需要的素材张数（无资料时按2只）
function s.xyzneed(tc)
	local req=s.xyzreq[tc:GetCode()]
	return (req and req.count) or 2
end
--严格校验：素材张数 + 素材等级必须等于目标阶级 + 目标怪自身素材文本
function s.xyzvalid(tc,sg)
	if not tc or not tc:IsType(TYPE_XYZ) then return false end
	local lv=tc:GetRank()
	if lv<=0 then return false end
	local has_set=false
	local x=sg:GetFirst()
	while x do
		if not x:IsType(TYPE_MONSTER) then return false end
		if x:GetLevel()~=lv then return false end
		if x:IsSetCard(0x555) then has_set=true end
		x=sg:GetNext()
	end
	local req=s.xyzreq[tc:GetCode()]
	if req then
		if req.level and lv~=req.level then return false end
		if req.must_set and not has_set then return false end
	end
	return sg:GetCount()==s.xyzneed(tc)
end
--这张卡(c)与池子(mg：不含 c 的同等级怪兽组)能否凑出符合该超量怪兽素材文本的素材组
function s.xyzable(tc,mg,c)
	local lv=tc:GetRank()
	if lv<=0 or c:GetLevel()~=lv then return false end
	local req=s.xyzreq[tc:GetCode()]
	if req and req.level and lv~=req.level then return false end
	--自身就是「残霞」怪兽，故「包含「残霞」怪兽」恒成立；只需张数够
	local cnt=1
	local x=mg:GetFirst()
	while x do
		cnt=cnt+1
		x=mg:GetNext()
	end
	return cnt>=s.xyzneed(tc)
end
function s.xyzcheck(e,tp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(s.xyzfilter,tp,LOCATION_EXTRA,0,nil,e,tp)
	local tc=g:GetFirst()
	while tc do
		local lv=tc:GetRank()
		if lv>0 and c:GetLevel()==lv then
			local mg=Duel.GetMatchingGroup(s.xyzmatfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,c,lv)
			if s.xyzable(tc,mg,c) then return true end
		end
		tc=g:GetNext()
	end
	return false
end
function s.xyztg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return s.xyzcheck(e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.xyzop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local g=Duel.GetMatchingGroup(s.xyzfilter,tp,LOCATION_EXTRA,0,nil,e,tp)
	--只能选择「素材能凑齐、且符合该怪兽自身素材文本」的超量怪兽
	local ok={}
	local x=g:GetFirst()
	while x do
		local lv=x:GetRank()
		if lv>0 and c:GetLevel()==lv then
			local mgx=Duel.GetMatchingGroup(s.xyzmatfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,c,lv)
			if s.xyzable(x,mgx,c) then ok[s.cid(x)]=true end
		end
		x=g:GetNext()
	end
	local tf=function(fc) return ok[s.cid(fc)]==true end
	if not Duel.IsExistingMatchingCard(tf,tp,LOCATION_EXTRA,0,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=Duel.SelectMatchingCard(tp,tf,tp,LOCATION_EXTRA,0,1,1,nil):GetFirst()
	if not tc then return end
	local lv=tc:GetRank()
	local need=s.xyzneed(tc)-1
	if need<1 then need=1 end
	local mg=Duel.GetMatchingGroup(s.xyzmatfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,c,lv)
	if mg:GetCount()<need then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
	local sg=mg:Select(tp,need,need,nil)
	if sg:GetCount()<need then return end
	sg:AddCard(c)
	--最终严格校验（素材文本 + 素材等级 + 素材张数）
	if not s.xyzvalid(tc,sg) then return end
	tc:SetMaterial(sg)
	Duel.Overlay(tc,sg)
	if Duel.SpecialSummon(tc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)>0 then
	tc:CompleteProcedure()
	Duel.ShuffleHand(tp)
	end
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
function s.bfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:IsAbleToExtra()
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SendtoHand(c,nil,REASON_EFFECT)>0 then
		--回到手卡后给对方确认
		Duel.ConfirmCards(1-tp,c)
		if s.excount(tp)>=7 and Duel.IsExistingMatchingCard(s.bfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
			Duel.BreakEffect()
			local g=Duel.GetMatchingGroup(s.bfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
			if #g>0 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
		end
	end
end
