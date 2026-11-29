--无根之人的故国
local cm,m=GetID()
function cm.initial_effect(c)
	aux.AddCodeList(c,29014311)
	--发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCountLimit(1,m+EFFECT_COUNT_CODE_OATH)
	c:RegisterEffect(e0)
	--①：1回合1次（每张卡各自1次），发动时从以下3个效果选择1个
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,1))
	--e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_FZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(cm.eftg)
	e1:SetOperation(cm.efop)
	c:RegisterEffect(e1)
end
--「方舟骑士团」卡
function cm.arknight(c)
	return c:IsSetCard(0x87af) or (_G["c"..c:GetCode()] and _G["c"..c:GetCode()].named_with_Arknight)
end
--有「无根之人的故国」卡名记述的卡
function cm.mentioned(c)
	return aux.IsCodeListed(c,29014311)
end
--恶魔族「方舟骑士团」怪兽或有「无根之人的故国」卡名记述的怪兽
function cm.monster(c)
	if not c:IsType(TYPE_MONSTER) then return false end
	if c:IsRace(RACE_FIEND) and cm.arknight(c) then return true end
	return cm.mentioned(c)
end
function cm.thfilter(c)
	return cm.monster(c) and (c:IsAbleToHand() or c:IsAbleToGrave())
end
function cm.gyfilter(c,e,tp)
	if not cm.monster(c) then return false end
	if c:IsAbleToHand() then return true end
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function cm.stfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and cm.mentioned(c) and c:IsSSetable() and not c:IsType(TYPE_FIELD)
end
--①：发动时选择效果
function cm.eftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.IsExistingMatchingCard(cm.thfilter,tp,LOCATION_DECK,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(cm.gyfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
	local b3=Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(cm.stfilter,tp,LOCATION_DECK,0,1,nil)
	if chk==0 then return b1 or b2 or b3 end
	local ops={}
	local ids={}
	if b1 then
		ops[#ops+1]=1
		ids[#ids+1]=aux.Stringid(m,2)
	end
	if b2 then
		ops[#ops+1]=2
		ids[#ids+1]=aux.Stringid(m,3)
	end
	if b3 then
		ops[#ops+1]=3
		ids[#ids+1]=aux.Stringid(m,4)
	end
	local op=Duel.SelectOption(tp,table.unpack(ids))
	local mode=ops[op+1]
	e:SetLabel(mode)
	if mode==1 then
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
		Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
	elseif mode==2 then
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
	else
		Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_DECK)
	end
end
function cm.efop(e,tp,eg,ep,ev,re,r,rp)
	local mode=e:GetLabel()
	if mode==1 then
		--从卡组选1只怪兽加入手卡或送去墓地
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local tc=Duel.SelectMatchingCard(tp,cm.thfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
		if not tc then return end
		if tc:IsAbleToGrave() and (not tc:IsAbleToHand() or Duel.SelectOption(tp,1190,1191)==1) then
			Duel.SendtoGrave(tc,REASON_EFFECT)
		else
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,tc)
		end
	elseif mode==2 then
		--从自己墓地选1只怪兽加入手卡或特殊召唤
		local g=Duel.GetMatchingGroup(cm.gyfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
		if g:GetCount()==0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
		local tc=g:Select(tp,1,1,nil):GetFirst()
		if not tc then return end
		local b1=tc:IsAbleToHand()
		local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
		if b2 and (not b1 or Duel.SelectOption(tp,1190,1152)==1) then
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		elseif b1 then
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,tc)
		end
	elseif mode==3 then
		--从卡组把1张魔法·陷阱卡盖放
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
		local tc=Duel.SelectMatchingCard(tp,cm.stfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
		if tc then Duel.SSet(tp,tc) end
	end
end
