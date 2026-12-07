--破碎世界的恶魔-对立
local s,id,o=GetID()

function s.initial_effect(c)
	--超量召唤 (仅通过专属条件重叠召唤)
	c:EnableReviveLimit()
	aux.AddXyzProcedure(c,nil,99,99,s.ovfilter,aux.Stringid(id,0),2,s.xyzop)

	--①：「破碎世界的恶魔-对立」在自己场上只能有1只表侧表示存在
	c:SetUniqueOnField(1,0,id)

	--②：获得超量素材中的暗属性「破碎世界」怪兽的全部效果（不会被无效化）
	if not s.copy_table then
		s.copy_table=setmetatable({},{__mode="k"})
	end
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_ADJUST)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetOperation(s.copyop)
	c:RegisterEffect(e2)
	local e2_sp=Effect.CreateEffect(c)
	e2_sp:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2_sp:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2_sp:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2_sp:SetOperation(s.copyop)
	c:RegisterEffect(e2_sp)

	--③：双方回合1次，墓地吸材 + 对方卡里侧除外
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_REMOVE+CATEGORY_LEAVE_GRAVE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCountLimit(1)
	e3:SetTarget(s.ovtg)
	e3:SetOperation(s.ovop)
	c:RegisterEffect(e3)
end

-- === 超量召唤叠加手续 ===
function s.ovfilter(c)
	-- 自己场上有「破碎世界的魔术师」在作为超量素材中的9阶超量怪兽
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:IsRank(9)
		and c:GetOverlayGroup():IsExists(Card.IsCode,1,nil,6100148)
end

function s.rmcostfilter(c)
	return c:IsCode(6100310) and c:IsAbleToRemoveAsCost() -- 「命定的开端」
end

function s.xyzop(e,tp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.rmcostfilter,tp,LOCATION_HAND+LOCATION_GRAVE,LOCATION_GRAVE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.rmcostfilter,tp,LOCATION_HAND+LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil)
	if #g>0 then
		Duel.Remove(g,POS_FACEUP,REASON_COST)
	end
end

-- === 效果②：动态复制超量素材效果 ===
function s.matfilter(c)
	return c:IsSetCard(0x616) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_MONSTER)
end

function s.copyop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsLocation(LOCATION_MZONE) or c:IsStatus(STATUS_SUMMONING) then return end
	
	if c:GetFlagEffect(id)==0 then
		c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
		s.copy_table[c]={}
	end
	local map=s.copy_table[c]
	
	local og=c:GetOverlayGroup():Filter(s.matfilter,nil)
	local cur_codes={}
	for mc in aux.Next(og) do
		local code=mc:GetOriginalCode()
		cur_codes[code]=true
	end
	
	-- 移除已经脱离超量素材的怪兽效果
	for code,cid in pairs(map) do
		if not cur_codes[code] then
			if cid and cid~=0 then
				c:ResetEffect(cid,RESET_COPY)
			end
			map[code]=nil
		end
	end
	
	-- 复制新加入超量素材的怪兽效果
	for code,_ in pairs(cur_codes) do
		if not map[code] then
			local cid=c:CopyEffect(code,RESET_EVENT+RESETS_STANDARD,1)
			map[code]=cid or 0
		end
	end
end

-- === 效果③：对方卡里侧除外 + 墓地卡重叠 ===
function s.rmfilter(c,tp)
	return c:IsAbleToRemove(tp,POS_FACEDOWN)
end

function s.ovtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_GRAVE,0,1,nil)
		and Duel.IsExistingTarget(s.rmfilter,tp,0,LOCATION_ONFIELD,1,nil,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
	local g1=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_GRAVE,0,1,1,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g2=Duel.SelectTarget(tp,s.rmfilter,tp,0,LOCATION_ONFIELD,1,1,nil,tp)
	e:SetLabelObject(g1:GetFirst())
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g1,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g2,1,0,0)
end

function s.ovop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc1=e:GetLabelObject()
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tc2=g:GetFirst()
	if tc2==tc1 then tc2=g:GetNext() end
	
	-- 作为对象的对方的卡里侧除外
	if tc2 and tc2:IsRelateToEffect(e) then
		Duel.Remove(tc2,POS_FACEDOWN,REASON_EFFECT)
	end
	-- 自己的卡在这张卡下面重叠作为超量素材
	if c:IsRelateToEffect(e) and c:IsFaceup() and c:IsType(TYPE_XYZ)
		and tc1 and tc1:IsRelateToEffect(e) and aux.NecroValleyFilter()(tc1) then
		Duel.Overlay(c,tc1)
	end
end