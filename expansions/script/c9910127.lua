--战车道少女·橙黄白毫
Duel.LoadScript("c9910100.lua")
function c9910127.initial_effect(c)
	--special summon
	QutryZcd.SelfSpsummonEffect(c,CATEGORY_RECOVER+CATEGORY_DRAW,false,c9910127.exchk2,false,c9910127.beftd2,true,nil)
end
function c9910127.exchk2(e,tp)
	return Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_DECK,0,1,nil)
end
function c9910127.thfilter(c,typ)
	return c:IsFaceup() and (c:GetType()&typ)&(TYPE_MONSTER+TYPE_SPELL+TYPE_TRAP)~=0 and (c:IsAbleToHand() or c:IsAbleToExtra())
end
function c9910127.beftd2(e,tp)
	local g1=Duel.GetDecktopGroup(tp,1)
	local tc=g1:GetFirst()
	local g2=Duel.GetMatchingGroup(c9910127.thfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil,tc:GetType())
	if #g2>0 then g1:Merge(g2) end
	if #g1==0 then return false end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local sg=g1:Select(tp,1,1,nil)
	Duel.HintSelection(sg)
	local sc=sg:GetFirst()
	if sc==tc then Duel.DisableShuffleCheck() end
	if Duel.SendtoHand(sc,nil,REASON_EFFECT)==0 or not sc:IsLocation(LOCATION_HAND+LOCATION_EXTRA) then return false end
	return true
end
