--织巢之血 幻指护父 (33310462)
--①：这张卡特殊召唤成功的场合才能发动。从墓地·额外卡组表侧表示的卡中把1只「幻指」或「织巢」怪兽特殊召唤。
--②：以场上1只怪兽为对象才能发动。在那只怪兽上放置3个流血指示物。那之后，这张卡在场上表侧表示存在期间只有1次可以再让以下效果适用。
--●那只怪兽当作永续魔法在魔法·陷阱区域放置，卡名也当作「闭馆-装置艺术第1号“各位四散的肉与骨将化为观众席”」使用。
--  那之后，可以从卡组·墓地把那个同名卡在自己的魔法·陷阱区域表侧表示放置。
--③：已是被破坏的这张卡在墓地存在的场合，没有得到过以下效果的自己场上的原本卡名为「斩烬织巢之刃 良秀」的怪兽得到以下效果。
--●这张卡的攻击力上升500，发动的效果变成在对方回合也能发动的效果。
local s,id=GetID()

s.VHisc_WEAVENEST=true
s.VHisc_HUANZHI=true
local CARD_GALLERY=33310470
local CARD_RYOSHU=33310451
local EFFECT_RYOSHU_QUICK=0x53360001
--流血指示物（0x10000 以下属于“需要授予许可”的指示物区间，放置前必须先给该卡授予许可）
local COUNTER_BLEED=0x356a
--②的●效果：这张卡在场上表侧表示存在期间只能适用1次
local FLAG_BULLET=id+1

function s.initial_effect(c)
	--连接召唤手续
	c:EnableReviveLimit()
	aux.AddLinkProcedure(c,nil,2,99,s.lcheck)

	--①：这张卡特殊召唤成功的场合才能发动，从墓地·额外卡组表侧表示的卡中把1只「幻指」或「织巢」怪兽特殊召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)

	--②：以场上1只怪兽为对象，在那只怪兽上放置3个流血指示物
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_COUNTER)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+10000)
	e2:SetTarget(s.cttg)
	e2:SetOperation(s.ctop)
	c:RegisterEffect(e2)

	--③：给予良秀攻击力上升效果
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetTargetRange(LOCATION_MZONE,0)
	e3:SetCondition(s.grantcon)
	e3:SetTarget(s.atktg)
	e3:SetValue(500)
	c:RegisterEffect(e3)
	--③：给予良秀对方回合发动效果的标记
	local ge=Effect.CreateEffect(c)
	ge:SetType(EFFECT_TYPE_SINGLE)
	ge:SetCode(EFFECT_RYOSHU_QUICK)
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetTargetRange(LOCATION_MZONE,0)
	e4:SetCondition(s.grantcon)
	e4:SetTarget(s.granttg)
	e4:SetLabelObject(ge)
	c:RegisterEffect(e4)
end

--==================== 连接素材 ====================
function s.matfilter(c)
	return c.VHisc_WEAVENEST or c.VHisc_HUANZHI
end

function s.lcheck(g,lc,sumtype,tp)
	return g:IsExists(s.matfilter,1,nil)
end

--==================== ① ====================
--自己墓地·自己额外卡组表侧表示的「幻指」或「织巢」怪兽
function s.spfilter(c,e,tp)
	if not c:IsType(TYPE_MONSTER) or c:IsType(TYPE_TOKEN) then return false end
	if not (c.VHisc_HUANZHI or c.VHisc_WEAVENEST) then return false end
	--额外卡组的卡必须是表侧表示存在的卡
	if c:IsLocation(LOCATION_EXTRA) and not c:IsFaceup() then return false end
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_EXTRA,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_EXTRA)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_EXTRA,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

--==================== ② ====================
--作为对象的怪兽（表侧的场上怪兽）
function s.tgfilter(c,e)
	return c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsType(TYPE_MONSTER) and not c:IsImmuneToEffect(e)
end

function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and s.tgfilter(chkc,e) end
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,e) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,e)
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,g,1,0,COUNTER_BLEED)
end

--在怪兽上放置3个流血指示物
--（0x356a 属于需要许可的指示物，先用 EnableCounterPermit 补授许可，避免 IsCanAddCounter 为假导致放置失败）
function s.addcounter(tc)
	if not tc:IsCanAddCounter(COUNTER_BLEED,3) then
		tc:EnableCounterPermit(COUNTER_BLEED)
	end
	return tc:AddCounter(COUNTER_BLEED,3)
end

function s.ctop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) or not s.tgfilter(tc,e) then return end
	--放置3个流血指示物（必须处理）
	if not s.addcounter(tc) then return end
	--●效果：这张卡在场上表侧表示存在期间只有1次可以适用
	if not c:IsRelateToEffect(e) or not c:IsFaceup() or c:GetFlagEffect(FLAG_BULLET)~=0 then return end
	if not tc:IsRelateToEffect(e) or not s.tgfilter(tc,e) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,3)) then return end
	c:RegisterFlagEffect(FLAG_BULLET,RESET_EVENT+RESETS_STANDARD,0,1)
	Duel.BreakEffect()
	s.tospell(c,tp,tc)
end

--那只怪兽当作永续魔法「闭馆-装置艺术第1号…」在魔法·陷阱区域放置
function s.tospell(c,tp,tc)
	local p=tc:GetControler()
	if Duel.GetLocationCount(p,LOCATION_SZONE)<=0 then return end
	if not Duel.MoveToField(tc,tp,p,LOCATION_SZONE,POS_FACEUP,true) then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EFFECT_CHANGE_TYPE)
	e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_MSCHANGE)
	tc:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_ADD_CODE)
	e2:SetValue(CARD_GALLERY)
	tc:RegisterEffect(e2)
	tc:RegisterFlagEffect(CARD_GALLERY,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,4))
	--那之后：可以从卡组·墓地把同名卡（闭馆-装置艺术第1号）在自己的魔法·陷阱区域表侧表示放置
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	if not Duel.IsExistingMatchingCard(s.galleryfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,5)) then return end
	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local g=Duel.SelectMatchingCard(tp,s.galleryfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if #g==0 then return end
	Duel.MoveToField(g:GetFirst(),tp,tp,LOCATION_SZONE,POS_FACEUP,true)
	Duel.ShuffleDeck(tp)
end

function s.galleryfilter(c)
	return c:IsCode(CARD_GALLERY)
end

--==================== ③（未变更） ====================
function s.grantcon(e)
	return e:GetHandler():IsReason(REASON_DESTROY)
end

function s.gravefilter(c)
	return c:IsCode(id) and c:IsReason(REASON_DESTROY) and not c:IsDisabled()
end

function s.granttg(e,c)
	if not c:IsFaceup() or not c:IsCode(CARD_RYOSHU) then return false end
	local h=e:GetHandler()
	local g=Duel.GetMatchingGroup(s.gravefilter,h:GetControler(),LOCATION_GRAVE,0,nil)
	local tc=g:GetFirst()
	while tc do
		if tc~=h and tc:GetFieldID()<h:GetFieldID() then return false end
		tc=g:GetNext()
	end
	c:RegisterFlagEffect(33310451,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,2))
	return true
end

function s.atktg(e,c)
	if not c:IsFaceup() or not c:IsCode(CARD_RYOSHU) then return false end
	local h=e:GetHandler()
	local g=Duel.GetMatchingGroup(s.gravefilter,h:GetControler(),LOCATION_GRAVE,0,nil)
	local tc=g:GetFirst()
	while tc do
		if tc~=h and tc:GetFieldID()<h:GetFieldID() then return false end
		tc=g:GetNext()
	end
	return true
end
