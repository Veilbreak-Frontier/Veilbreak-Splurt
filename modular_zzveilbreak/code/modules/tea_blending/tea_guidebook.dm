// In-round illustrated guidebook for the Tea Blending module.

/obj/item/book/manual/tea_blending
	name = "The Art of Loose-Leaf Tea"
	desc = "An illustrated pocket guide to drying botanicals, blending custom loose-leaf teas, harmonic synergies, and restorative herbal infusions."
	icon_state = "book"
	starting_author = "The Nanotrasen Culinary & Botanical Guild"
	starting_title = "The Art of Loose-Leaf Tea"
	starting_content = {"
		<html><head><style>
			body { font-family: Georgia, serif; line-height: 1.45; padding: 14px; color: #261e16; background: #faf5eb; }
			h1 { font-size: 19px; border-bottom: 2px solid #4e8b63; padding-bottom: 5px; color: #274e34; margin-bottom: 6px; }
			h2 { font-size: 14px; margin-top: 16px; margin-bottom: 6px; color: #356b47; border-bottom: 1px solid #d8ceb8; padding-bottom: 2px; }
			.callout { background: #efe7d6; border-left: 4px solid #4e8b63; padding: 8px 10px; margin: 10px 0; font-size: 12px; }
			table { width: 100%; border-collapse: collapse; margin-top: 6px; font-size: 12px; }
			th { background: #356b47; color: #faf5eb; text-align: left; padding: 5px 6px; }
			td { border-bottom: 1px solid #ddd2be; padding: 5px 6px; vertical-align: top; }
			tr:nth-child(even) td { background: #f3ece0; }
			ul { padding-left: 18px; margin: 6px 0; font-size: 12px; }
			li { margin-bottom: 4px; }
		</style></head><body>
		<h1>The Art of Loose-Leaf Tea</h1>
		<p style="font-size: 12px; margin-top: 0;"><i>A field and lounge manual for drying botanicals, crafting harmonic blends, and steeping restorative infusions.</i></p>

		<div class="callout">
			<b>Quick-Start Loop:</b><br>
			1. <b>Dry:</b> Place fresh tea leaves, flowers, herbs, fruit, or mushrooms on a <b>Drying Rack</b> until dried.<br>
			2. <b>Blend:</b> Use dried botanicals on a <b>Loose-Leaf Tea Tin</b> (up to <b>2</b> ingredients at Novice, <b>3</b> at Journeyman, and <b>4</b> at Master skill). Use a <b>Pen</b> to set the Blend Name, Tasting Notes, or Gift Dedication, and a <b>Crayon</b> to tint the label.<br>
			3. <b>Steep:</b> Scoop leaves into a <b>Porcelain Gaiwan</b> (3 steeps per scoop) or <b>Mesh Tea Infuser</b> (1 cup). Add at least <b>10u of water</b> (or <b>milk</b> for a tea latte, plus optional <b>honey/sugar</b> for extra sweetness and potency) and use in-hand.<br>
			4. <b>Reset:</b> <b>Alt-Click</b> a Gaiwan anytime to dump spent leaves.
		</div>

		<h2>1. Botanical Effects &amp; Herbal Remedies</h2>
		<p style="font-size: 12px; margin: 4px 0;">Medicinal remedies scale directly with the blender's <b>Tea Blending</b> skill level.</p>
		<table>
			<tr>
				<th style="width: 26%;">Effect &amp; Moodlet</th>
				<th style="width: 34%;">Physiological Benefit</th>
				<th style="width: 40%;">Key Botanicals</th>
			</tr>
			<tr>
				<td><b>Cooling Burn Salve</b><br><i>(+3 Restorative)</i></td>
				<td>Cools skin heat and heals <b>burn damage</b> (scales with skill).</td>
				<td>Dried Aloe Vera, Golden Chrysanthemum, Dried Vale.</td>
			</tr>
			<tr>
				<td><b>Bruise Poultice</b><br><i>(+3 Restorative)</i></td>
				<td>Mends <b>brute damage</b> and contusions (scales with skill).</td>
				<td>Echinacea Petals, Holy Tulsi, Cahnroot, Dried Shand.</td>
			</tr>
			<tr>
				<td><b>Slime-Safe Detox</b><br><i>(+2 Clarifying)</i></td>
				<td>Reduces <b>toxin damage</b> directly without injecting reagents (100% Slime-safe).</td>
				<td>Aged Pu-erh, Elderflower, Sliced Ginger Root, Roasted Garlic, Galaxythistle, Spaceman's Trumpet, Dried Amauri.</td>
			</tr>
			<tr>
				<td><b>Concussion Clarity</b><br><i>(+2 Calming)</i></td>
				<td>Heals <b>brain damage</b>, clears dizziness/confusion, and cures mild concussions at Journeyman+.</td>
				<td>Golden Ginkgo, Blue Lotus, Void-Kissed Silverleaf, Dried Surik.</td>
			</tr>
			<tr>
				<td><b>Blood &amp; Breath Tonic</b><br><i>(+2 Second Wind)</i></td>
				<td>Restores <b>blood volume</b> and clears <b>oxygen loss</b>.</td>
				<td>Ashen Cinderleaf, Dried Redbeet, Drakebeet Root, Dried Nofruit.</td>
			</tr>
			<tr>
				<td><b>Overall Restorative</b><br><i>(+3 Restorative)</i></td>
				<td>Gentle full-body brute, burn, and toxin recovery.</td>
				<td>Ambrosia Deus, Reishi Mushroom.</td>
			</tr>
			<tr>
				<td><b>Energizing</b><br><i>(+2 Focused)</i></td>
				<td>Restores stamina and clears sleepiness and drowsiness.</td>
				<td>Darjeeling First Flush, Tea Aspera, Tea Astra, Ceremonial Matcha, Roasted Coffee, Dried Jurlmah.</td>
			</tr>
			<tr>
				<td><b>Second Wind</b><br><i>(+2 Revitalized)</i></td>
				<td>Strong stamina recovery and breath replenishment.</td>
				<td>Yerba Mate, Roasted Oolong, Smoked Lapsang, Ambrosia Gaia, Carrot, Sweet Potato, Nakati, Vaporsac.</td>
			</tr>
			<tr>
				<td><b>Clarifying &amp; Sobering</b><br><i>(+2 Clear-Headed)</i></td>
				<td>Clears drunkenness, dizziness, and confusion.</td>
				<td>Spring Sencha, Lemongrass, Lime Peel, Blessed Melon Rind.</td>
			</tr>
			<tr>
				<td><b>Throat-Soothing</b><br><i>(+2 Silky)</i></td>
				<td>Eases stuttering and slurred speech.</td>
				<td>Silver Needle White Tea, Honeybush, Osmanthus Blossoms, Lemon Peel.</td>
			</tr>
			<tr>
				<td><b>Calming</b><br><i>(+2 Tranquil)</i></td>
				<td>Steadies jitters and clears minor hallucinations.</td>
				<td>Passionflower, Toasted Genmaicha, Chamomile, Garden Herbs, Geranium, White Lily, Dried Apple, Golden Chanterelle, Golden Sultanas, Dried Muli.</td>
			</tr>
			<tr>
				<td><b>Relaxing</b><br><i>(+3 Unwound)</i></td>
				<td>Eases stamina fatigue and minor aches.</td>
				<td>Roasted Hojicha, Spiced Rooibos, Lavender, Poppy Petals, Dried Plum, Toasted Korta Nut, Sweet Milkmelon.</td>
			</tr>
			<tr>
				<td><b>Uplifting &amp; Joyful</b><br><i>(+4 Blissful)</i></td>
				<td>Strong mood boost and warm cheer.</td>
				<td>Bergamot Leaf, Hibiscus, Harebell, Sunflower, Berries, Blue Cherries, Pineapple, Bungo, Orange Peel, Roasted Cacao, Dried Catnip, Raisins, Dried Kiri.</td>
			</tr>
			<tr>
				<td><b>Warm &amp; Romantic</b><br><i>(+3 Flushed)</i></td>
				<td>Cozy chest warmth and affectionate moodlet.</td>
				<td>Night-Blooming Jasmine, Rose Petals, Dried Cherries, Vanilla Bean, Dried Piru.</td>
			</tr>
			<tr>
				<td><b>Cooling &amp; Chilled</b><br><i>(+2 Refreshed)</i></td>
				<td>Lowers body temperature and refreshes against heat.</td>
				<td>Peppermint, Frost Chili Flakes, Dried Watermelon, Dried Thaadra.</td>
			</tr>
			<tr>
				<td><b>Fiery &amp; Spiced</b><br><i>(+2 Toasty)</i></td>
				<td>Warms body temperature against cold environments.</td>
				<td>Cinnamon Bark, Green Cardamom, Chili Flakes, Pink Peppercorns, Dried Gelthi.</td>
			</tr>
			<tr>
				<td><b>Buzzed &amp; Dreamy</b><br><i>(+3 Whimsical)</i></td>
				<td>Cozy tipsy warmth or dreamy visual shimmer.</td>
				<td>Ambrosia Leaf, Dried Toechtauese, Moonflower, Liberty Cap, Fairy Grass, Dried Telriis.</td>
			</tr>
			<tr>
				<td><b>Luminescent &amp; Astral</b><br><i>(+2–3 Radiant)</i></td>
				<td>Soft bioluminescent or starlight aura around the drinker.</td>
				<td>Starlight Butterfly Pea, Glowberries, Glowshroom Cap, Lanternfruit Peel, Astral Banana Peel, Prismatic Petals.</td>
			</tr>
		</table>

		<h2>2. Harmonic Blend Synergies (+1 Potency)</h2>
		<table>
			<tr>
				<th style="width: 45%;">Botanical Pairing</th>
				<th style="width: 55%;">Harmonic Synergy Name</th>
			</tr>
			<tr><td>Chamomile + Lavender</td><td><b>Tranquil Lullaby Synergy</b></td></tr>
			<tr><td>Chamomile + Passionflower</td><td><b>Midnight Serenity Synergy</b></td></tr>
			<tr><td>Tea Astra + Jasmine</td><td><b>Imperial Dragon Pearl Synergy</b></td></tr>
			<tr><td>Tea Aspera + Bergamot Leaf</td><td><b>Classic Captain's Earl Grey Synergy</b></td></tr>
			<tr><td>Tea Aspera + Green Cardamom</td><td><b>Spiced Frontier Masala Chai Synergy</b></td></tr>
			<tr><td>Spiced Rooibos + Vanilla Bean</td><td><b>Velvet Redbush Chai Synergy</b></td></tr>
			<tr><td>Peppermint + Lemongrass</td><td><b>Glacial Meadow Clarity Synergy</b></td></tr>
			<tr><td>Silver Needle White Tea + Osmanthus</td><td><b>Golden Autumn Blossom Synergy</b></td></tr>
			<tr><td>Smoked Lapsang + Roasted Cacao</td><td><b>Fireside Mocha Ember Synergy</b></td></tr>
			<tr><td>Ceremonial Matcha + Vanilla Bean</td><td><b>Jade Velvet Matcha Synergy</b></td></tr>
			<tr><td>Ceremonial Matcha + Toasted Genmaicha</td><td><b>Toasted Matcha-Genmaicha Synergy</b></td></tr>
			<tr><td>Roasted Oolong + Osmanthus</td><td><b>High Mountain Orchid-Apricot Synergy</b></td></tr>
			<tr><td>Roasted Hojicha + Toasted Korta Nut</td><td><b>Toasted Hazelnut-Hojicha Synergy</b></td></tr>
			<tr><td>Aged Pu-erh + Golden Chrysanthemum</td><td><b>Imperial Chrysanthemum Pu-erh Synergy</b></td></tr>
			<tr><td>Hibiscus + Rose Petals</td><td><b>Crimson Velvet Bouquet Synergy</b></td></tr>
			<tr><td>Blue Lotus + Moonflower</td><td><b>Astral Midnight Dream Synergy</b></td></tr>
			<tr><td>Void-Kissed Silverleaf + Blue Lotus</td><td><b>Abyssal Astral Clarity Synergy</b></td></tr>
			<tr><td>Starlight Butterfly Pea + Lemon or Lime</td><td><b>Color-Shifting Astral Violet Synergy</b> <i>(turns liquor vibrant violet!)</i></td></tr>
			<tr><td>Dried Apple + Cinnamon Bark</td><td><b>Orchard Spiced Apple-Cinnamon Synergy</b></td></tr>
			<tr><td>Sliced Ginger Root + Lemon Peel</td><td><b>Golden Ginger-Lemon Remedy Synergy</b></td></tr>
		</table>

		<h2>3. Hydroponics Seed Mutations</h2>
		<ul>
			<li><b>Mutating Tea Aspera:</b> Yields <i>Tea Astra</i>, <i>Silver Needle White Tea</i>, <i>Smoked Lapsang</i>, <i>Chamomile</i>, <i>Spiced Rooibos</i>, <i>Golden Ginkgo</i>, <i>Roasted Oolong</i>, <i>Ceremonial Matcha</i>, <i>Aged Pu-erh</i>, <i>Honeybush</i>, <i>Yerba Mate</i>, <i>Toasted Genmaicha</i>, <i>Bergamot</i>, <i>Spring Sencha</i>, <i>Darjeeling</i>, <i>Roasted Hojicha</i>, <i>Ashen Cinderleaf</i>, and <i>Void-Kissed Silverleaf</i>.</li>
			<li><b>Mutating Herbs:</b> Yields <i>Peppermint</i>, <i>Lemongrass</i>, <i>Holy Tulsi</i>, <i>Green Cardamom</i>, <i>Ginger Root</i>, and <i>Cinnamon Bark</i>.</li>
			<li><b>Mutating Poppies &amp; Lilies:</b> Yields <i>Lavender</i>, <i>Hibiscus</i>, <i>Osmanthus</i>, <i>Jasmine</i>, <i>Blue Lotus</i>, <i>Elderflower</i>, <i>Echinacea</i>, <i>Golden Chrysanthemum</i>, <i>Starlight Butterfly Pea</i>, and <i>Passionflower</i>.</li>
			<li><b>Station &amp; Xenoarch Mix-Ins:</b> Almost any edible station fruit, berry, melon, root, mushroom, or xenoarchaeological plant can be dried on a Drying Rack and blended into a tin!</li>
		</ul>
		</body></html>
	"}

/datum/crafting_recipe/tea_blending_book
	name = "The Art of Loose-Leaf Tea (Guidebook)"
	result = /obj/item/book/manual/tea_blending
	reqs = list(/obj/item/paper = 2)
	time = 2 SECONDS
	category = CAT_MISC
