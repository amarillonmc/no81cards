local s,id=GetID()
function s.initial_effect(c)
	-- 同调召唤限制
	c:EnableReviveLimit()
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_SPELLCASTER),aux.NonTuner(nil),1,1)
	aux.AddCodeList(c,33344455)

	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,0))
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCondition(s.altsyncon)
	e0:SetTarget(s.altsyntg)
	e0:SetOperation(s.altsynop)
	e0:SetValue(SUMMON_TYPE_SYNCHRO) -- 标记这是一次同调召唤
	c:RegisterEffect(e0)

	-- ================= 效果 ① =================
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.thcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)

	-- ================= 效果 ② =================
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_TODECK+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end

-- =========== 仪式怪兽专属同调判定与操作 ===========
function s.ritfilter(c,sc)
	return c:IsFaceup() and c:IsRace(RACE_SPELLCASTER) and c:IsType(TYPE_RITUAL) and c:IsCanBeSynchroMaterial(sc)
end
function s.lv4filter(c,sc)
	-- 必须是4星，且不能是调整
	return c:IsFaceup() and c:GetLevel()==4 and c:IsNotTuner(sc) and c:IsCanBeSynchroMaterial(sc)
end

function s.altsyncon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	local g1=Duel.GetMatchingGroup(s.ritfilter,tp,LOCATION_MZONE,0,nil,c)
	local g2=Duel.GetMatchingGroup(s.lv4filter,tp,LOCATION_MZONE,0,nil,c)
	if #g1==0 or #g2==0 then return false end
	-- 寻找合法的 1+1 组合
	for tc1 in aux.Next(g1) do
		for tc2 in aux.Next(g2) do
			if tc1~=tc2 then
				local mg=Group.FromCards(tc1,tc2)
				if Duel.GetLocationCountFromEx(tp,tp,mg,c)>0 then return true end
			end
		end
	end
	return false
end

function s.altsyntg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local g1=Duel.GetMatchingGroup(s.ritfilter,tp,LOCATION_MZONE,0,nil,c)
	local g2=Duel.GetMatchingGroup(s.lv4filter,tp,LOCATION_MZONE,0,nil,c)
	local valid_pairs={}
	for tc1 in aux.Next(g1) do
		for tc2 in aux.Next(g2) do
			if tc1~=tc2 then
				local mg=Group.FromCards(tc1,tc2)
				if Duel.GetLocationCountFromEx(tp,tp,mg,c)>0 then
					table.insert(valid_pairs,{tc1,tc2})
				end
			end
		end
	end
	if #valid_pairs==0 then return false end

	-- 先选魔法师族仪式怪兽
	local sg1=Group.CreateGroup()
	for _,pair in ipairs(valid_pairs) do
		sg1:AddCard(pair[1])
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SMATERIAL)
	local tc1=sg1:CancelableSelect(tp,1,1,nil):GetFirst()
	if not tc1 then return false end

	-- 再选对应的4星非调整怪兽
	local sg2=Group.CreateGroup()
	for _,pair in ipairs(valid_pairs) do
		if pair[1]==tc1 then
			sg2:AddCard(pair[2])
		end
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SMATERIAL)
	local tc2=sg2:Select(tp,1,1,nil):GetFirst()
	
	-- 保存选中的素材
	local mat=Group.FromCards(tc1,tc2)
	mat:KeepAlive()
	e:SetLabelObject(mat)
	return true
end

function s.altsynop(e,tp,eg,ep,ev,re,r,rp,c)
	local mat=e:GetLabelObject()
	if not mat then return end
	c:SetMaterial(mat)
	-- 送去墓地，并标记为同调素材
	Duel.SendtoGrave(mat,REASON_MATERIAL+REASON_SYNCHRO)
	mat:DeleteGroup()
end
-- ===================================================

-- ==================== 下面是原始效果 ====================
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_ONFIELD,0,1,nil) end
	Duel.Hint(HINT_SELECT,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_ONFIELD,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end
function s.thfilter(c)
	return aux.IsCodeListed(c,33344455) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECT,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

function s.spcfilter(c)
	return (c:IsType(TYPE_MONSTER) or c:IsType(TYPE_SPELL)) and c:IsDiscardable()
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.spcfilter,tp,LOCATION_HAND,0,2,nil) end
	Duel.Hint(HINT_SELECT,tp,HINTMSG_DISCARD)
	local g=Duel.SelectMatchingCard(tp,s.spcfilter,tp,LOCATION_HAND,0,2,2,nil)
	Duel.SendtoGrave(g,REASON_COST+REASON_DISCARD)
	
	local tc1=g:GetFirst()
	local tc2=g:GetNext()
	local t1=tc1:IsType(TYPE_MONSTER) and TYPE_MONSTER or TYPE_SPELL
	local t2=tc2:IsType(TYPE_MONSTER) and TYPE_MONSTER or TYPE_SPELL
	
	local opt=3
	if t1==TYPE_MONSTER and t2==TYPE_MONSTER then
		opt=1
	elseif t1==TYPE_SPELL and t2==TYPE_SPELL then
		opt=2
	end
	e:SetLabel(opt)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) 
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		local opt=e:GetLabel()
		if opt==1 then
			local g=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,nil)
			if #g>0 then
				Duel.Hint(HINT_SELECT,tp,HINTMSG_RTOHAND)
				local sg=g:Select(tp,1,1,nil)
				Duel.BreakEffect()
				Duel.SendtoHand(sg,nil,REASON_EFFECT)
			end
		elseif opt==2 then
			local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,LOCATION_GRAVE,LOCATION_GRAVE,nil)
			if #g>0 then
				Duel.Hint(HINT_SELECT,tp,HINTMSG_TODECK)
				local sg=g:Select(tp,1,2,nil)
				Duel.BreakEffect()
				Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
			end
		elseif opt==3 then
			if Duel.IsPlayerCanDraw(tp,1) then
				Duel.BreakEffect()
				Duel.Draw(tp,1,REASON_EFFECT)
			end
		end
	end
end