--c33330183 通灵兽 守鹤
--超量/效果怪兽 阶级8 地属性 兽族 攻2300/守2500
--这张卡用「通灵术」的效果才能特殊召唤。自己对「通灵兽 守鹤」1回合只能有1次特殊召唤。
--①：这张卡特殊召唤成功的场合，以这张卡以外自己·对方场上各最多1张卡为对象才能发动。
--    那些卡在这张卡下面叠放当作超量素材。
--②：1回合1次，自己·对方的主要阶段以及战斗阶段才能发动。
--    这张卡的1只超量素材怪兽特殊召唤。
local s,id,o=GetID()
--系列判定键：与 c33330180.lua（通灵术）的 SPN="SpiritBeast"、c33330182.lua（通灵兽 熊猫）保持一致
s.setname="SpiritBeast"
--「通灵术」的卡片代码（本卡的特殊召唤条件判定用）
local SP_CARD=33330180

--特殊召唤条件：只有「通灵术」的效果才能把这张卡特殊召唤（也不能超量召唤/其他卡的效果特召）
function s.splimit(e,se,sp,st)
	return se~=nil and se:GetHandler():IsCode(SP_CARD)
end

function s.initial_effect(c)
	--不调用 EnableReviveLimit()：本卡连超量召唤也不能进行，只能用「通灵术」的效果出场
	--（其他卡从墓地/除外/额外把这张卡特殊召唤，也会被 s.splimit 判定为不可）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(s.splimit)
	c:RegisterEffect(e1)

	--自己对「通灵兽 守鹤」1回合只能有1次特殊召唤（与 c33330182.lua 熊猫 的写法一致）
	if c.SetSPSummonOnce then
		c:SetSPSummonOnce(id)
	end

	--①：这张卡特殊召唤成功的场合，以这张卡以外自己·对方场上各最多1张卡为对象才能发动。
	--那些卡在这张卡下面叠放当作超量素材。
	--原文「场合…才能发动」→ 可选的诱发效果（入连锁、取对象），带 DELAY 以免错过时点
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))		--提示文本取自 CDB 的 strings[0]
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetTarget(s.attg)
	e2:SetOperation(s.atop)
	c:RegisterEffect(e2)

	--②：1回合1次，自己·对方的主要阶段以及战斗阶段才能发动。
	--这张卡的1只超量素材怪兽特殊召唤。
	--原文无「以…为对象」→ 不取对象，处理时（连锁解决时）再选素材
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))		--提示文本取自 CDB 的 strings[1]
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	--主要阶段1·2以及战斗阶段（伤害步骤不可发动，符合「主要阶段以及战斗阶段」的裁定）
	e3:SetHintTiming(0,TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END)
	e3:SetCondition(s.matcon)
	e3:SetTarget(s.mattg)
	e3:SetOperation(s.matop)
	c:RegisterEffect(e3)
end

--①：可被叠放当作超量素材的卡（token 不能成为超量素材）
function s.atfilter(c)
	return c:IsCanOverlay() and not c:IsType(TYPE_TOKEN)
end

--①：对象选择
--规则：自己・对方场上各最多1张，但可以不选某一方场上的卡；合计最低必须选1张
function s.attg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.atfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c)
	end
	local tg=Group.CreateGroup()
	--自己场上（这张卡以外）：0~1张；若对方场上没有可选卡，则这里必须选1张
	local g1=Duel.GetMatchingGroup(s.atfilter,tp,LOCATION_ONFIELD,0,c)
	--对方场上：0~1张；若自己场上没有选到卡，则这里必须选1张
	local g2=Duel.GetMatchingGroup(s.atfilter,tp,0,LOCATION_ONFIELD,c)
	if #g1>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
		tg:Merge(g1:Select(tp,(#g2==0) and 1 or 0,1,nil))
	end
	if #g2>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
		tg:Merge(g2:Select(tp,(#tg==0) and 1 or 0,1,nil))
	end
	Duel.SetTargetCard(tg)
end

--①：处理：那些卡在这张卡下面叠放当作超量素材
function s.atop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	local tg=Group.CreateGroup()
	for tc in aux.Next(g) do
		if tc~=c and tc:IsCanOverlay() and not tc:IsType(TYPE_TOKEN) and not tc:IsImmuneToEffect(e) then
			--被叠放的卡若自身是超量怪兽，先按规则把它的超量素材送去墓地（参考 c19333122 等写法）
			local og=tc:GetOverlayGroup()
			if #og>0 then Duel.SendtoGrave(og,REASON_RULE) end
			tg:AddCard(tc)
		end
	end
	if #tg>0 then
		Duel.Overlay(c,tg)
	end
end

--②：发动时机：自己・对方的主要阶段1·2以及战斗阶段
function s.matcon(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2 or ph==PHASE_BATTLE
end

--②：可作为超量素材被特殊召唤的怪兽
function s.matfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end

function s.mattg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and c:GetOverlayGroup():IsExists(s.matfilter,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_OVERLAY)
end

--②：处理：不取对象，在连锁解决时选择1只超量素材怪兽并特殊召唤
--（从超量素材中特殊召唤，该卡离开超量素材即视为「取除」）
function s.matop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local g=c:GetOverlayGroup():Filter(s.matfilter,nil,e,tp)
	if #g==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tg=g:Select(tp,1,1,nil)
	if #tg>0 then
		Duel.SpecialSummon(tg,0,tp,tp,false,false,POS_FACEUP)
	end
end
