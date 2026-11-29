-- 卡片代码占位：33344455
local s,id=GetID()
function s.initial_effect(c)
	-- 必须添加卡名记述，以确保相关配合卡生效
	aux.AddCodeList(c,33344455)
	
	-- 连接召唤设定：包含「33344455」的仪式怪兽或「33344455」2只以上
	c:EnableReviveLimit()
	aux.AddLinkProcedure(c,s.matfilter,2,5)
	
	-- ①：这张卡特殊召唤的场合，从手卡·卡组把1只有「33344455」卡名记述的怪兽送去墓地才能发动。自己墓地·除外状态的1张卡回到手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.thcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	
	-- ②：自己·对方回合1次，从卡组把1张满足发动条件的有「33344455」卡名记述的魔法·陷阱卡送去墓地才能发动。那张卡发动时的效果适用。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+2)
	e2:SetCost(s.cpcost)
	e2:SetTarget(s.cptg)
	e2:SetOperation(s.cpop)
	c:RegisterEffect(e2)
	
	-- ③：这张卡为让魔法师族怪兽或者魔法·陷阱卡的效果发动而被送去墓地的场合才能发动。这张卡特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCountLimit(1,id+1)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end

-- ==========================================
-- 连接召唤素材判定
-- ==========================================
function s.matfilter(c,lc,sumtype,tp)
	return (c:IsType(TYPE_RITUAL,lc,sumtype,tp) and aux.IsCodeListed(c,33344455)) or c:IsCode(33344455)
end

-- ==========================================
-- ① 效果逻辑
-- ==========================================
function s.costfilter(c)
	return c:IsType(TYPE_MONSTER) and aux.IsCodeListed(c,33344455) and c:IsAbleToGraveAsCost()
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(Card.IsAbleToHand),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end

-- ==========================================
-- ② 效果逻辑 (复制魔法·陷阱卡效果)
-- ==========================================
function s.cpfilter(c,e,tp,eg,ep,ev,re,r,rp)
	if not (c:IsType(TYPE_SPELL+TYPE_TRAP) and aux.IsCodeListed(c,33344455) and c:IsAbleToGraveAsCost()) then return false end
	local te=c:CheckActivateEffect(false,true,false)
	return te~=nil
end
function s.cpcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cpfilter,tp,LOCATION_DECK,0,1,nil,e,tp,eg,ep,ev,re,r,rp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cpfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp,eg,ep,ev,re,r,rp)
	Duel.SendtoGrave(g,REASON_COST)
	
	local tc=g:GetFirst()
	local te,ceg,cep,cev,cre,cr,crp=tc:CheckActivateEffect(false,true,true)
	e:SetProperty(te:GetProperty())
	local tg=te:GetTarget()
	if tg then tg(e,tp,ceg,cep,cev,cre,cr,crp,1) end
	te:SetLabelObject(e:GetLabelObject())
	e:SetLabelObject(te)
	Duel.ClearTargetCard()
end
function s.cptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- Target已经在Cost阶段处理完毕以确保与复制逻辑兼容
	if chk==0 then return true end
end
function s.cpop(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	if not te then return end
	e:SetLabelObject(te:GetLabelObject())
	local op=te:GetOperation()
	if op then op(e,tp,eg,ep,ev,re,r,rp) end
end

-- ==========================================
-- ③ 效果逻辑
-- ==========================================
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	--条件1：必须是作为Cost被送去墓地
	if not c:IsReason(REASON_COST) then return false end
	
	--条件2：检查发动的效果(re)
	if not re then return false end
	local rc=re:GetHandler()
	
	--情况A：魔法卡的效果发动
	if re:IsActiveType(TYPE_SPELL+TYPE_TRAP) then return true end
	
	--情况B：魔法师族怪兽的效果发动
	if re:IsActiveType(TYPE_MONSTER) and rc:IsRace(RACE_SPELLCASTER) then return true end
	
	return false
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end