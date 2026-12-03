--织巢之痕 幻指缚械者 (33310456)
local s,id=GetID()
s.VHisc_WEAVENEST=true
s.VHisc_HUANZHI=true
local CARD_RYOSHU=33310451
local CARD_FATHER=33310462
--流血指示物（0x10000 以下属于“需要授予许可”的指示物区间，放置前必须先给该卡授予许可）
local COUNTER_BLEED=0x356a

function s.initial_effect(c)
	--①：自己场上有「幻指」或「织巢」怪兽存在的场合才能发动。手卡·墓地的这张卡特殊召唤。那之后，给与对方200伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)

	--②：对方场上的怪兽把效果发动时，放置1个流血指示物，可以让那只怪兽的效果无效化（永久）
	--   “对方把效果发动时”需要在连锁中插入并真的把这次发动无效，必须用 QUICK_O（咒文速度2）；
	--   用 TRIGGER_O（速度1）时既可能不提示，也无法无效对方的起动效果/诱发即时效果。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_COUNTER+CATEGORY_NEGATE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+10000)
	e2:SetCondition(s.chcon)
	e2:SetTarget(s.chtg)
	e2:SetOperation(s.chop)
	c:RegisterEffect(e2)

	--②：对方场上的怪兽进行战斗的攻击宣言时，放置1个流血指示物，可以让那只怪兽的效果无效化（永久）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_COUNTER+CATEGORY_NEGATE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+10000)
	e3:SetCondition(s.atkcon)
	e3:SetTarget(s.atktg)
	e3:SetOperation(s.atkop)
	c:RegisterEffect(e3)

	--③：已是被破坏的这张卡在墓地存在的场合，赋予「斩烬织巢之刃 良秀」破坏耐性
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetTargetRange(LOCATION_MZONE,0)
	e4:SetCondition(s.grcon)
	e4:SetTarget(s.indtg)
	e4:SetValue(s.indct)
	--e4:SetValue(aux.tgoval)--1回合只有1次不被战斗·对方的效果破坏
	c:RegisterEffect(e4)
	--③：给予「斩烬织巢之刃 良秀」效果
	local ge=Effect.CreateEffect(c)
	ge:SetDescription(aux.Stringid(id,3))
	ge:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	ge:SetOperation(s.btop)
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e5:SetRange(LOCATION_GRAVE)
	e5:SetTargetRange(LOCATION_MZONE,0)
	e5:SetCondition(s.grantcon)
	e5:SetTarget(s.granttg)
	e5:SetLabelObject(ge)
	c:RegisterEffect(e5)
end

--==================== ① ====================
--「幻指」或「织巢」怪兽
function s.seriesfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and (c.VHisc_WEAVENEST or c.VHisc_HUANZHI)
end

function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.seriesfilter,tp,LOCATION_MZONE,0,1,nil)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,c:GetLocation())
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,200)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		Duel.BreakEffect()
		Duel.Damage(1-tp,200,REASON_EFFECT)
	end
end

--==================== ② ====================
--自己场上·墓地存在「织巢之血 幻指护父」
function s.fatherfilter(c)
	return c:IsFaceup() and c:IsCode(CARD_FATHER)
end

function s.fathercon(tp)
	return Duel.IsExistingMatchingCard(s.fatherfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil)
end

--这张卡在怪兽区域守备表示存在
function s.defcon(e)
	local c=e:GetHandler()
	return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsPosition(POS_FACEUP_DEFENSE)
end

--对方场上的表侧怪兽
function s.enemymon(c,tp)
	return c~=nil and c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsControler(1-tp)
end

--在怪兽上放置1个流血指示物
--（0x356a 属于需要许可的指示物，先用 EnableCounterPermit 补授许可，避免 IsCanAddCounter 为假导致效果无法发动）
function s.addcounter(c,tc,tp)
	if not s.enemymon(tc,tp) then return false end
	if not tc:IsCanAddCounter(COUNTER_BLEED,1) then
		tc:EnableCounterPermit(COUNTER_BLEED)
	end
	return tc:AddCounter(COUNTER_BLEED,1)
end

--让那只怪兽的效果无效化（永久）：只要它还以表侧表示留在场上就持续，离场/变成里侧表示时解除
function s.disable(c,tc)
	if not tc or not tc:IsLocation(LOCATION_MZONE) or not tc:IsFaceup() then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_DISABLE_EFFECT)
	e2:SetValue(RESET_TURN_SET)
	tc:RegisterEffect(e2)
end

--②-1：对方场上的怪兽把效果发动时
function s.chcon(e,tp,eg,ep,ev,re,r,rp)
	if not s.defcon(e) then return false end
	return ep==1-tp and re:GetHandler():IsOnField() and re:GetHandler():IsRelateToEffect(re) and re:IsActiveType(TYPE_MONSTER)
end

function s.chtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local rc=re and re:GetHandler()
	if chk==0 then return s.enemymon(rc,tp) end
	--把这只怪兽记下来，处理阶段直接用，不依赖那时的 re
	e:SetLabelObject(rc)
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,rc,1,0,COUNTER_BLEED)
	if s.fathercon(tp) then
		local sg=Group.CreateGroup()
		sg:AddCard(rc)
		Duel.SetOperationInfo(0,CATEGORY_NEGATE,sg,1,0,0)
	end
end

function s.chop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not s.defcon(e) then return end
	local rc=e:GetLabelObject()
	if not s.enemymon(rc,tp) then
		rc=re and re:GetHandler()
	end
	--放置指示物（必须放置）
	if not s.addcounter(c,rc,tp) then return end
	if not s.fathercon(tp) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,4)) then return end
	Duel.BreakEffect()
	--先把这次发动无效，再把那只怪兽的效果永久无效化
	Duel.NegateRelatedChain(rc,RESET_TURN_SET)
	s.disable(c,rc)
end

--②-2：对方场上的怪兽进行战斗的攻击宣言时
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	if not s.defcon(e) then return false end
	local c=e:GetHandler()
	local ac=Duel.GetAttacker()
	local tc=Duel.GetAttackTarget()
	if not ac:IsControler(1-tp) then ac,tc=tc,ac end
	return ac and ac:IsControler(1-tp) and ac:IsFaceup()
end

function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ac=Duel.GetAttacker()
	local tc=Duel.GetAttackTarget()
	if not ac:IsControler(1-tp) then ac,tc=tc,ac end
	if chk==0 then return s.enemymon(ac,tp) end
	e:SetLabelObject(ac)
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,ac,1,0,COUNTER_BLEED)
	if s.fathercon(tp) then
		local sg=Group.CreateGroup()
		sg:AddCard(ac)
		Duel.SetOperationInfo(0,CATEGORY_NEGATE,sg,1,0,0)
	end
end

function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not s.defcon(e) then return end
	local ac=e:GetLabelObject()
	if not s.enemymon(ac,tp) then
		ac=Duel.GetAttacker()
	end
	if not s.addcounter(c,ac,tp) then return end
	if not s.fathercon(tp) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,4)) then return end
	Duel.BreakEffect()
	--攻击宣言没有“发动的效果”可以无效，因此直接把那只怪兽的效果永久无效化
	s.disable(c,ac)
end
--③给与卡片标识
function s.btop(e,tp,eg,ep,ev,re,r,rp)
	
end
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
	c:RegisterFlagEffect(33310451,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,3))
	return true
end

--==================== ③（未变更） ====================
--墓地中只让1张已被破坏的同名卡赋予效果，避免耐性叠加
function s.destroyedfilter(c,fid)
	return c:IsCode(id) and c:IsReason(REASON_DESTROY) and c:GetFieldID()<fid
end

function s.grcon(e)
	local c=e:GetHandler()
	if not c:IsReason(REASON_DESTROY) then return false end
	return not Duel.IsExistingMatchingCard(s.destroyedfilter,c:GetControler(),LOCATION_GRAVE,0,1,c,c:GetFieldID())
end

function s.indtg(e,c)
	return c:IsFaceup() and c:IsCode(CARD_RYOSHU) --and s.flag(c)
end

function s.indct(e,re,r,rp)
	if re:GetHandlerPlayer()==e:GetHandlerPlayer() then return false end
	return (r&(REASON_BATTLE+REASON_EFFECT))~=0
end
function s.flag(c)
	c:RegisterFlagEffect(CARD_RYOSHU,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,3))
	return true
end
