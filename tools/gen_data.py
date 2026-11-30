import json

chains = [
 ("garden","Enchanted Garden", ["Seed","Sprout","Tiny Plant","Flower Bud","Blooming Flower","Magical Flower","Crystal Flower","Eternal Bloom"]),
 ("kitchen","Mystic Kitchen", ["Wild Berry","Berry Basket","Sweet Ingredient","Mixing Bowl","Fresh Pastry","Magical Cake","Royal Dessert","Enchanted Feast"]),
 ("workshop","Forest Workshop", ["Twig","Wood Bundle","Wooden Plank","Tool Set","Crafted Furniture","Fine Workshop","Artisan Workshop","Masterwork"]),
 ("crystal","Crystal Alchemy", ["Crystal Dust","Small Crystal","Blue Crystal","Crystal Cluster","Magic Stone","Enchanted Gem","Royal Crystal","Heart of Magic"]),
 ("sanctuary","Fairy Sanctuary", ["Fairy Dust","Fairy Seed","Fairy Flower","Fairy Home","Fairy Lantern","Fairy Garden","Fairy Sanctuary","Eternal Sanctuary"]),
]
rarities = ["common","common","common","uncommon","uncommon","rare","epic","legendary"]
unlock_lv = {"garden":1,"kitchen":6,"workshop":11,"crystal":16,"sanctuary":21}
items=[]
for cid, cname, tiers in chains:
    for i, tname in enumerate(tiers, start=1):
        items.append({
          "item_id": "%s_t%d" % (cid, i),
          "chain_id": cid, "tier": i,
          "display_name": tname,
          "description": "%s of the %s chain (tier %d/8)." % (tname, cname, i),
          "rarity": rarities[i-1],
          "sell_value": (2**(i-1))*5,
          "icon": "res://assets/items/%s_t%d.svg" % (cid, i),
          "unlock_level": unlock_lv[cid] if i<=2 else unlock_lv[cid]+ (i-2),
          "merge_result": ("%s_t%d" % (cid, i+1)) if i<8 else None
        })
json.dump({"chains":[{"id":c,"name":n,"unlock_level":unlock_lv[c],"tiers":8} for c,n,_ in chains],"items":items}, open("data/items/items.json","w"), indent=1)
json.dump({"chains":[{"id":c,"name":n,"unlock_level":unlock_lv[c]} for c,n,_ in chains]}, open("data/chains/chains.json","w"), indent=1)

gens=[
 {"generator_id":"garden_pot","chain_id":"garden","display_name":"Garden Pot","energy_cost":1,"cooldown_s":45,"max_charges":12,"unlock_level":1},
 {"generator_id":"kitchen_table","chain_id":"kitchen","display_name":"Kitchen Table","energy_cost":2,"cooldown_s":60,"max_charges":12,"unlock_level":6},
 {"generator_id":"workshop_bench","chain_id":"workshop","display_name":"Workshop Bench","energy_cost":2,"cooldown_s":75,"max_charges":10,"unlock_level":11},
 {"generator_id":"crystal_shrine","chain_id":"crystal","display_name":"Crystal Shrine","energy_cost":3,"cooldown_s":90,"max_charges":10,"unlock_level":16},
 {"generator_id":"fairy_tree","chain_id":"sanctuary","display_name":"Fairy Tree","energy_cost":3,"cooldown_s":120,"max_charges":8,"unlock_level":21},
]
json.dump({"generators":gens}, open("data/generators/generators.json","w"), indent=1)

def lv(i,name,obj,gens_avail,reward,intro=False,tutorial=None,restores=None,diff=1):
    return {"id":i,"name":name,"objective":obj,"generators":gens_avail,
       "reward":{"coins":reward[0],"gems":reward[1],"energy":reward[2]},
       "unlock_level":i,"difficulty":diff,"tutorial":tutorial or [],
       "intro":intro,"restores":restores or []}
G1=["garden_pot"]; G2=["garden_pot","kitchen_table"]; G3=G2+["workshop_bench"]; G4=G3+["crystal_shrine"]; G5=G4+["fairy_tree"]
L=[]
L.append(lv(1,"First Sprout",{"type":"collect_tier","chain":"garden","tier":2,"qty":1},G1,(50,0,10),True,["drag","merge"],[],1))
L.append(lv(2,"Green Fingers",{"type":"collect_tier","chain":"garden","tier":2,"qty":2},G1,(60,0,10),False,["generator"],[],1))
L.append(lv(3,"Tiny Garden",{"type":"collect_tier","chain":"garden","tier":3,"qty":1},G1,(70,1,10),False,[],[],2))
L.append(lv(4,"Budding Promise",{"type":"deliver","item_id":"garden_t3","qty":2},G1,(90,1,15),False,["order"],[],2))
L.append(lv(5,"Bloom Awakening",{"type":"collect_tier","chain":"garden","tier":4,"qty":1},G1,(120,2,20),False,[],["garden:1"],3))
L.append(lv(6,"Sweet Discovery",{"type":"collect_tier","chain":"kitchen","tier":2,"qty":1},G2,(120,2,20),True,["new_chain_kitchen"],[],2))
L.append(lv(7,"Berry Work",{"type":"deliver","item_id":"kitchen_t2","qty":2},G2,(140,2,20),False,[],[],3))
L.append(lv(8,"Two Gardens",{"type":"collect_tier","chain":"garden","tier":4,"qty":1},G2,(150,2,25),False,[],[],3))
L.append(lv(9,"Mixing Magic",{"type":"collect_tier","chain":"kitchen","tier":3,"qty":2},G2,(170,3,25),False,["inventory"],[],3))
L.append(lv(10,"Kitchen Warm-Up",{"type":"deliver","item_id":"kitchen_t3","qty":2},G2,(200,3,30),False,[],["kitchen:1"],4))
L.append(lv(11,"Timber Call",{"type":"collect_tier","chain":"workshop","tier":2,"qty":1},G3,(200,3,30),True,["new_chain_workshop"],[],3))
L.append(lv(12,"Plank Day",{"type":"collect_tier","chain":"workshop","tier":3,"qty":1},G3,(220,3,30),False,["generator_upgrade"],[],3))
L.append(lv(13,"Triple Craft",{"type":"deliver","item_id":"workshop_t2","qty":3},G3,(250,4,30),False,[],[],4))
L.append(lv(14,"Furniture Dream",{"type":"collect_tier","chain":"workshop","tier":4,"qty":1},G3,(280,4,35),False,[],[],4))
L.append(lv(15,"Workshop Rising",{"type":"deliver","item_id":"garden_t4","qty":2},G3,(300,5,40),False,[],["workshop:1","garden:2"],5))
L.append(lv(16,"Crystal Whisper",{"type":"collect_tier","chain":"crystal","tier":2,"qty":1},G4,(300,5,40),True,["new_chain_crystal"],[],4))
L.append(lv(17,"Blue Light",{"type":"collect_tier","chain":"crystal","tier":3,"qty":1},G4,(330,5,40),False,[],[],4))
L.append(lv(18,"Sanctuary Grounds",{"type":"deliver","item_id":"crystal_t2","qty":3},G4,(360,6,45),False,[],["crystal:1"],5))
L.append(lv(19,"Crossroads",{"type":"collect_tier","chain":"workshop","tier":4,"qty":2},G4,(380,6,45),False,[],[],5))
L.append(lv(20,"Crystal Heart",{"type":"collect_tier","chain":"crystal","tier":4,"qty":1},G4,(420,7,50),False,[],["crystal:2"],6))
L.append(lv(21,"Fairy Lights",{"type":"collect_tier","chain":"sanctuary","tier":2,"qty":1},G5,(420,7,50),True,["new_chain_sanctuary"],[],5))
L.append(lv(22,"Dust to Home",{"type":"collect_tier","chain":"sanctuary","tier":3,"qty":1},G5,(450,7,50),False,[],[],5))
L.append(lv(23,"Grand Orders",{"type":"deliver","item_id":"sanctuary_t2","qty":3},G5,(480,8,55),False,[],["sanctuary:1"],6))
L.append(lv(24,"Lantern Night",{"type":"collect_tier","chain":"sanctuary","tier":4,"qty":1},G5,(520,8,55),False,[],[],6))
L.append(lv(25,"Master Crafter",{"type":"collect_tier","chain":"crystal","tier":5,"qty":1},G5,(550,9,60),False,[],["garden:3"],7))
L.append(lv(26,"Feast Day",{"type":"deliver","item_id":"kitchen_t4","qty":2},G5,(600,10,60),False,[],["kitchen:2"],7))
L.append(lv(27,"Sanctuary Grand",{"type":"collect_tier","chain":"sanctuary","tier":5,"qty":1},G5,(650,10,65),False,[],["sanctuary:2"],8))
L.append(lv(28,"Eternal Push",{"type":"collect_tier","chain":"garden","tier":6,"qty":1},G5,(700,12,70),False,[],["workshop:2"],8))
L.append(lv(29,"Heart of Magic",{"type":"collect_tier","chain":"crystal","tier":6,"qty":1},G5,(800,14,80),False,[],["crystal:3"],9))
L.append(lv(30,"Eternal Bloom",{"type":"collect_tier","chain":"sanctuary","tier":6,"qty":1},G5,(1000,20,100),False,[],["sanctuary:3","garden:4","kitchen:3","workshop:3","crystal:4"],10))
json.dump({"levels":L}, open("data/levels/levels.json","w"), indent=1)

quests=[
 {"id":"merge_10","event":"merged","need":10,"reward":{"coins":100,"gems":1,"energy":10},"name":"First Merges"},
 {"id":"merge_100","event":"merged","need":100,"reward":{"coins":300,"gems":3,"energy":30},"name":"Merge Apprentice"},
 {"id":"merge_500","event":"merged","need":500,"reward":{"coins":800,"gems":8,"energy":60},"name":"Merge Master"},
 {"id":"gen_25","event":"generated","need":25,"reward":{"coins":120,"gems":1,"energy":15},"name":"Producer"},
 {"id":"order_5","event":"order_completed","need":5,"reward":{"coins":250,"gems":3,"energy":25},"name":"Reliable Supplier"},
 {"id":"level_5","event":"level_completed","need":5,"reward":{"coins":300,"gems":5,"energy":40},"name":"Explorer"},
]
json.dump({"quests":quests}, open("data/quests/quests.json","w"), indent=1)
orders=[]
for lvd in L:
    o=lvd["objective"]
    if o["type"]=="deliver":
        orders.append({"id":"order_l%d" % lvd["id"],"level_id":lvd["id"],"item_id":o["item_id"],"qty":o["qty"],"reward":{"coins":40+lvd["id"]*5,"gems":1 if lvd["id"]<20 else 2,"energy":10}})
json.dump({"orders":orders}, open("data/quests/orders.json","w"), indent=1)
areas=[
 {"id":"garden","name":"Forgotten Garden","stages":[{"stage":1,"unlock_level":5,"label":"Cleared"},{"stage":2,"unlock_level":15,"label":"Restored"},{"stage":3,"unlock_level":25,"label":"Blooming"},{"stage":4,"unlock_level":30,"label":"Eternal"}]},
 {"id":"kitchen","name":"Mystic Kitchen","stages":[{"stage":1,"unlock_level":10,"label":"Cleaned"},{"stage":2,"unlock_level":26,"label":"Cooking"},{"stage":3,"unlock_level":30,"label":"Grand Feast"}]},
 {"id":"workshop","name":"Forest Workshop","stages":[{"stage":1,"unlock_level":15,"label":"Repaired"},{"stage":2,"unlock_level":28,"label":"Humming"},{"stage":3,"unlock_level":30,"label":"Masterwork"}]},
 {"id":"crystal","name":"Crystal Sanctuary","stages":[{"stage":1,"unlock_level":18,"label":"Lit"},{"stage":2,"unlock_level":20,"label":"Radiant"},{"stage":3,"unlock_level":29,"label":"Prismatic"},{"stage":4,"unlock_level":30,"label":"Heart"}]},
 {"id":"sanctuary","name":"Fairy Kingdom","stages":[{"stage":1,"unlock_level":23,"label":"Awakened"},{"stage":2,"unlock_level":27,"label":"Thriving"},{"stage":3,"unlock_level":30,"label":"Eternal"}]},
]
json.dump({"areas":areas}, open("data/restoration/restoration.json","w"), indent=1)
json.dump({"economy":{"max_energy":100,"regen_s":180,"notes":"No pay-to-win: gems optional, never required."}}, open("data/economy/economy.json","w"), indent=1)
print("levels:",len(L),"items:",len(items),"orders:",len(orders))
