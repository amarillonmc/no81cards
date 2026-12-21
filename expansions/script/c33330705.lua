--残霞苍彩
--c33330705
local s,id,o=GetID()
--33330700：33330711 ② 赋予的「墓地发动的效果变成对方回合也能发动」标记
s.GRANT=33330700
function s.initial_effect(c)
	--①：手卡起动，把包含这张卡的怪兽除外，从卡组·被除外的卡中把1只「残霞」仪式怪兽仪式召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.rittg)
	e1:SetOperation(s.ritop)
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
function s.cid(c)
	if Card.GetFieldID then return c:GetFieldID() end
	return c:GetCode()*65536+c:GetSequence()
end
--①：仪式怪兽候选（卡组 / 表侧除外）
function s.ritfilter(c,e,tp)
	if not (c:IsSetCard(0x555) and c:IsType(TYPE_RITUAL)) then return false end
	if c:IsLocation(LOCATION_DECK) then
		--卡组里的仪式怪兽：不依赖 IsCanBeSpecialSummoned
		--（部分核心对「卡组位置 + 仪式召唤类型」返回 false，会让候选组为空，① 连发动都做不到）
		--能否出场由仪式召唤时核心判定
		return true
	end
	--被除外的卡：必须表侧，且处于「可以被仪式召唤」的状态
	return c:IsFaceup() and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
end
function s.matfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
--素材等级合计（纯 Lua，不使用 Group:CheckWithSumGreater）
function s.lvsum(g)
	local sum=0
	local tc=g:GetFirst()
	while tc do
		sum=sum+tc:GetLevel()
		tc=g:GetNext()
	end
	return sum
end
--sg 里有多少只场上的怪兽（用于判断素材除外后是否有可用怪兽区）
function s.fieldcount(g)
	local n=0
	local tc=g:GetFirst()
	while tc do
		if tc:IsLocation(LOCATION_MZONE) then n=n+1 end
		tc=g:GetNext()
	end
	return n
end
function s.ritcheck(e,tp)
	local c=e:GetHandler()
	if not c:IsAbleToRemove() then return false end
	local g=Duel.GetMatchingGroup(s.ritfilter,tp,LOCATION_DECK+LOCATION_REMOVED,0,nil,e,tp)
	if g:GetCount()==0 then return false end
	local total=s.lvsum(Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,c))
	local tc=g:GetFirst()
	while tc do
		if total>=tc:GetLevel()-c:GetLevel() then return true end
		tc=g:GetNext()
	end
	return false
end
function s.rittg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return s.ritcheck(e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND+LOCATION_MZONE)
end
function s.ritop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsAbleToRemove() then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=Duel.SelectMatchingCard(tp,s.ritfilter,tp,LOCATION_DECK+LOCATION_REMOVED,0,1,1,nil,e,tp):GetFirst()
	if not tc then return end
	local sg=Group.FromCards(c)
	local rest=tc:GetLevel()-c:GetLevel()
	if rest>0 then
		local pool=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,c)
		--等级合计需要「以上」，只要池内总等级够就一定能凑到，否则直接不处理
		if s.lvsum(pool)<rest then return end
		while rest>0 do
			if pool:GetCount()<=0 then return end
			--候选集合用 Lua 表记录，避免 Group:IsContains / 额外参数传给 SelectMatchingCard
			local ok={}
			local x=pool:GetFirst()
			while x do
				ok[s.cid(x)]=true
				x=pool:GetNext()
			end
			local f=function(fc) return ok[s.cid(fc)]==true end
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
			local sel=Duel.SelectMatchingCard(tp,f,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil):GetFirst()
			if not sel then return end
			sg:AddCard(sel)
			rest=rest-sel:GetLevel()
			pool:RemoveCard(sel)
		end
	end
	--素材除外后需要有可用的怪兽区，否则不处理（避免白除外素材）
	if Duel.GetLocationCount(tp,LOCATION_MZONE)+s.fieldcount(sg)<=0 then return end
	Duel.Remove(sg,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)
	--【修正】原来只判断「被除外且表侧」，从卡组选出的仪式怪兽（仍在卡组）直接被跳过，导致仪式召唤不处理
	if not tc:IsLocation(LOCATION_DECK) and not (tc:IsLocation(LOCATION_REMOVED) and tc:IsFaceup()) then return end
		Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
	--兜底：核心拒绝「从卡组仪式召唤」时，改用带仪式召唤类型的特殊召唤（仍算仪式召唤，满足苏生限制）
	if not tc:IsLocation(LOCATION_MZONE) and tc:IsLocation(LOCATION_DECK)
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,false,POS_FACEUP)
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
	return c:IsFaceup() and c:IsType(TYPE_RITUAL) and c:IsAbleToDeck()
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
