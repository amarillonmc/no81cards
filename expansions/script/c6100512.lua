--均衡破灭的伊始
--文件名即卡号（GetID 取文件名）。
--描述文本使用 aux.Stringid(id,0)~aux.Stringid(id,2)，请按你的 strings.conf 生成规则补上对应文本。
local s,id,o=GetID()

local CODE_FOOL=6100146		--「破碎世界的愚者」
local CODE_MAGICIAN=6100148	--「破碎世界的魔术师」

function s.initial_effect(c)
	--①：从卡组·墓地把愚者、魔术师在双方场上各1只特殊召唤；那之后可以丢弃1张手卡，选场上1只怪兽回到手卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)

	--②：场上的光·暗属性怪兽被战斗·效果破坏送去墓地的场合，墓地的这张卡加入手卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.thcon)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end

--==================== ① 双方场上各1只特殊召唤 ====================

function s.spfilter(c,e,tp)
	return (c:IsCode(CODE_FOOL) or c:IsCode(CODE_MAGICIAN))
		and (c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp)
			or c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,1-tp))
end

--能够特殊召唤到对方场上的卡
function s.oppfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,1-tp)
		and Duel.GetLocationCount(1-tp,LOCATION_MZONE,tp)>0
end

--能够特殊召唤到自己场上，且另一张能够特殊召唤到对方场上的卡
function s.ownfilter(c,e,tp,g)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp)
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and g:IsExists(s.oppfilter,1,c,e,tp)
end

--两张卡必须分别是愚者和魔术师，且能够一左一右特殊召唤
function s.paircheck(g,e,tp)
	return aux.gfcheck(g,Card.IsCode,CODE_FOOL,CODE_MAGICIAN)
		and g:IsExists(s.ownfilter,1,nil,e,tp,g)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil,e,tp)
		return not Duel.IsPlayerAffectedByEffect(tp,59822133)
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.GetLocationCount(1-tp,LOCATION_MZONE,tp)>0
			and g:CheckSubGroup(s.paircheck,2,2,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,PLAYER_ALL,LOCATION_DECK+LOCATION_GRAVE)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil,e,tp)
	if not g:CheckSubGroup(s.paircheck,2,2,e,tp) then return end

	--先同时选择1只愚者和1只魔术师
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=g:SelectSubGroup(tp,s.paircheck,false,2,2,e,tp)
	if not sg or #sg~=2 then return end

	--再选择其中1只在自己场上特殊召唤，另1只在对方场上特殊召唤
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local own=sg:FilterSelect(tp,s.ownfilter,1,1,nil,e,tp,sg):GetFirst()
	if not own then return end
	local opp=(sg-own):GetFirst()
	if not opp then return end

	Duel.SpecialSummonStep(own,0,tp,tp,false,false,POS_FACEUP)
	Duel.SpecialSummonStep(opp,0,tp,1-tp,false,false,POS_FACEUP)
	Duel.SpecialSummonComplete()

	--那之后，可以丢弃1张手卡，选场上1只怪兽回到手卡
	local hg=Duel.GetMatchingGroup(Card.IsDiscardable,tp,LOCATION_HAND,0,nil)
	local mg=Duel.GetMatchingGroup(Card.IsType,tp,LOCATION_MZONE,LOCATION_MZONE,nil,TYPE_MONSTER)
	if #hg>0 and #mg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
		local dg=Duel.SelectMatchingCard(tp,Card.IsDiscardable,tp,LOCATION_HAND,0,1,1,nil)
		if #dg>0 and Duel.SendtoGrave(dg,REASON_EFFECT+REASON_DISCARD)>0 then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
			local tg=Duel.SelectMatchingCard(tp,Card.IsType,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,TYPE_MONSTER)
			if #tg>0 then
				Duel.SendtoHand(tg,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,tg)
			end
		end
	end
end

--==================== ② 墓地自身回到手卡 ====================

function s.thcfilter(c)
	return c:IsLocation(LOCATION_GRAVE) and c:IsPreviousLocation(LOCATION_ONFIELD)
		and c:IsType(TYPE_MONSTER)
		and (c:IsAttribute(ATTRIBUTE_LIGHT) or c:IsAttribute(ATTRIBUTE_DARK))
		and c:IsReason(REASON_DESTROY)
		and (c:IsReason(REASON_BATTLE) or c:IsReason(REASON_EFFECT))
end

function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.thcfilter,1,nil)
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SendtoHand(c,nil,REASON_EFFECT)>0 then
		Duel.ConfirmCards(1-tp,c)
	end
end