-- 设定卡片 ID
local s, id = GetID()

function s.initial_effect(c)
	-- ①：这张卡特殊召唤的场合才能发动。
	
	aux.AddCodeList(c,33344455)
	local e1 = Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id, 0))
	e1:SetCategory(CATEGORY_TODECK + CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_SINGLE + EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON)
	e1:SetCountLimit(1, id) -- HOPT: 这个卡名的①的效果1回合只能使用1次
	e1:SetTarget(s.drtg)
	e1:SetOperation(s.drop)
	c:RegisterEffect(e1)

	-- ②：对方场上的怪兽的攻击力，在战斗阶段期间下降300。
	local e2 = Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0, LOCATION_MZONE)
	e2:SetCondition(s.atkcon)
	e2:SetValue(-300)
	c:RegisterEffect(e2)

	-- ③：自己场上有33344455的卡名记述的怪兽被破坏的场合才能发动。
	local e3 = Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id, 1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY + EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1, id + EFFECT_COUNT_CODE_DUEL) -- OPD: ③的效果在决斗中只能使用1次
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	
	-- 注册该卡名涉及到的特定卡号 (用于 IsCodeListed 检测)
end

-------------------------------------------------------------------
-- ① 效果：回场抽卡
-------------------------------------------------------------------
function s.filter(c)
	-- 检测手卡中是否记述了 33344455
	return aux.IsCodeListed(c,33344455) and c:IsAbleToDeck()
end

function s.drtg(e, tp, eg, ep, ev, re, r, rp, chk)
	if chk == 0 then return Duel.IsPlayerCanDraw(tp, 1) 
		and Duel.IsExistingMatchingCard(s.filter, tp, LOCATION_HAND, 0, 1, nil) end
	Duel.SetOperationInfo(0, CATEGORY_TODECK, nil, 1, tp, LOCATION_HAND)
	Duel.SetOperationInfo(0, CATEGORY_DRAW, nil, 0, tp, 1)
end

function s.drop(e, tp, eg, ep, ev, re, r, rp)
	Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TODECK)
	local g = Duel.SelectMatchingCard(tp, s.filter, tp, LOCATION_HAND, 0, 1, 1, nil)
	if #g > 0 and Duel.SendtoDeck(g, nil, SEQ_DECKSHUFFLE, REASON_EFFECT) > 0 then
		Duel.BreakEffect()
		Duel.Draw(tp, 1, REASON_EFFECT)
	end
end

-------------------------------------------------------------------
-- ② 效果：战斗阶段减攻
-------------------------------------------------------------------
function s.atkcon(e)
	local ph = Duel.GetCurrentPhase()
	return ph >= PHASE_BATTLE_START and ph <= PHASE_BATTLE
end

-------------------------------------------------------------------
-- ③ 效果：墓地特招
-------------------------------------------------------------------
function s.spfilter(c, tp)
	-- 被破坏的是自己场上的怪兽，且记述了 33344455
	return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
		and aux.IsCodeListed(c,33344455) and c:IsReason(REASON_BATTLE + REASON_EFFECT)
end

function s.spcon(e, tp, eg, ep, ev, re, r, rp)
	return eg:IsExists(s.spfilter, 1, nil, tp)
end

function s.sptg(e, tp, eg, ep, ev, re, r, rp, chk)
	local c = e:GetHandler()
	if chk == 0 then return Duel.GetLocationCount(tp, LOCATION_MZONE) > 0
		and c:IsCanBeSpecialSummoned(e, 0, tp, false, false) end
	Duel.SetOperationInfo(0, CATEGORY_SPECIAL_SUMMON, c, 1, 0, 0)
end

function s.spop(e, tp, eg, ep, ev, re, r, rp)
	local c = e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.SpecialSummon(c, 0, tp, tp, false, false, POS_FACEUP)
	end
end