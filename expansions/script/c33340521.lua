--Card ID: 33344456 (Placeholder)
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	aux.AddCodeList(c,33344455) -- 记述「再绽的蓝翠雀」
	--
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EVENT_SPSUMMON_SUCCESS)
	e0:SetOperation(s.op)
	c:RegisterEffect(e0)
	--①：把手卡的1张「将会绽放的心之石」给对方观看才能发动。
	--这张卡从自己手卡·墓地当作仪式召唤特殊召唤，从墓地仪式召唤的场合，再选自己1张手卡回到卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,id-1)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)

	--②：把自己场上的1只魔法师族怪兽送去墓地才能发动。
	--从以下效果中选1个适用：
	--●从卡组最上面翻开7张卡，从那之中选最多2张卡名不同的魔法师族仪式怪兽加入手卡。
	--●从卡组把1张有「再绽的蓝翠雀」的卡名记述的卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_DECKDES)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)

	--③：这张卡为让魔法师族怪兽或者魔法卡的效果发动而被送去墓地的场合，
	--从卡组把1张有「再绽的蓝翠雀」的卡名记述的卡送去墓地。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_TOGRAVE+CATEGORY_DECKDES)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCountLimit(1,id+1)
	e3:SetCondition(s.tgcon)
	e3:SetTarget(s.tgtg)
	e3:SetOperation(s.tgop)
	c:RegisterEffect(e3)
	s.alice_effect=e3
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsCode(33344455) then
		Duel.RegisterFlagEffect(c:GetSummonPlayer(),33340602,0,0,1)
	end
end
-- === 效果① ===
function s.costfilter(c)
	--「将会绽放的心之石」ID: 33340530
	return c:IsCode(33340530) and not c:IsPublic()
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,1,nil)
	Duel.ConfirmCards(1-tp,g)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local from_grave = c:IsLocation(LOCATION_GRAVE)
	
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then
		c:CompleteProcedure()
		--如果是从墓地特召，处理回卡组效果
		if from_grave then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
			local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,1,nil)
			if #g>0 then
				Duel.BreakEffect()
				Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
			end
		end
	end
end

-- === 效果② ===
function s.cfilter(c)
	return c:IsRace(RACE_SPELLCASTER) and c:IsAbleToGraveAsCost()
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end

-- 效果②：翻卡过滤
function s.thfilter_excavate(c)
	return c:IsRace(RACE_SPELLCASTER) and c:IsType(TYPE_RITUAL) and c:IsAbleToHand()
end

-- 效果②：检索过滤 (记述「再绽的蓝翠雀」)
function s.thfilter_search(c)
	return aux.IsCodeListed(c,33344455) and c:IsAbleToHand()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 选项1条件：卡组至少7张
	local b1 = Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=7
	-- 选项2条件：卡组有记述卡
	local b2 = Duel.IsExistingMatchingCard(s.thfilter_search,tp,LOCATION_DECK,0,1,nil)
	
	if chk==0 then return b1 or b2 end
	
	local op=0
	if b1 and b2 then
		-- 这里的 Stringid(id,3) 建议设为 "翻开卡组"
		-- 这里的 Stringid(id,4) 建议设为 "加入手卡"
		op=Duel.SelectOption(tp,aux.Stringid(id,3),aux.Stringid(id,4))
	elseif b1 then
		op=Duel.SelectOption(tp,aux.Stringid(id,3))
	else
		op=Duel.SelectOption(tp,aux.Stringid(id,4))+1
	end
	
	e:SetLabel(op)
	
	if op==0 then
		e:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_DECKDES)
		-- 翻卡效果不一定能检索，所以这里只设Category即可，OperationInfo很难精确设定
	else
		e:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	end
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	
	-- ●从卡组最上面翻开7张卡...
	if op==0 then
		if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<7 then return end
		Duel.ConfirmDecktop(tp,7)
		local g=Duel.GetDecktopGroup(tp,7)
		if #g>0 then
			Duel.DisableShuffleCheck()
			local tg=g:Filter(s.thfilter_excavate,nil)
			if #tg>0 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
				-- 1. 选第1张
				local sg=tg:Select(tp,1,1,nil)
				local tc1=sg:GetFirst()
				
				-- 2. 检查是否还有卡名不同的卡
				if tg:IsExists(function(c) return not c:IsCode(tc1:GetCode()) end, 1, nil) then
					-- 询问是否选第2张 (注意：这里使用了 id,5，请在数据库添加描述，例如"是否继续选择？")
					if Duel.SelectYesNo(tp,aux.Stringid(id,5)) then 
						Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
						local sg2=tg:FilterSelect(tp,function(c) return not c:IsCode(tc1:GetCode()) end,1,1,nil)
						sg:Merge(sg2)
					end
				end
				
				Duel.SendtoHand(sg,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,sg)
			end
			Duel.ShuffleDeck(tp)
		end
		
	-- ●从卡组把1张有「再绽的蓝翠雀」的卡名记述的卡加入手卡。
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.thfilter_search,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
end

-- === 效果③ ===
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	--条件1：必须是作为Cost被送去墓地
	if not c:IsReason(REASON_COST) then return false end
	
	--条件2：检查发动的效果(re)
	if not re then return false end
	local rc=re:GetHandler()
	
	--情况A：魔法卡的效果发动
	if re:IsActiveType(TYPE_SPELL) then return true end
	
	--情况B：魔法师族怪兽的效果发动
	if re:IsActiveType(TYPE_MONSTER) and rc:IsRace(RACE_SPELLCASTER) then return true end
	
	return false
end
function s.tgfilter(c)
	--记述「再绽的蓝翠雀」的卡 (怪兽/魔法/陷阱均可)
	return aux.IsCodeListed(c,33344455) and c:IsAbleToGrave()
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end