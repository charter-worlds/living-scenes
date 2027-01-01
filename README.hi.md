<p align="center">
  <a href="README.ja.md">日本語</a> | <a href="README.zh.md">中文</a> | <a href="README.es.md">Español</a> | <a href="README.fr.md">Français</a> | <a href="README.md">English</a> | <a href="README.it.md">Italiano</a> | <a href="README.pt-BR.md">Português (BR)</a>
</p>

<p align="center">
  <img src="https://raw.githubusercontent.com/mcp-tool-shop-org/brand/main/logos/living-scenes/readme.png" width="400" alt="Living Scenes">
</p>

<p align="center">
  <a href="https://github.com/charter-worlds/living-scenes/actions/workflows/ci.yml"><img src="https://github.com/charter-worlds/living-scenes/actions/workflows/ci.yml/badge.svg" alt="Verify"></a>
  <a href="https://codecov.io/gh/charter-worlds/living-scenes"><img src="https://codecov.io/gh/charter-worlds/living-scenes/graph/badge.svg" alt="Coverage"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/code-MIT-457268" alt="MIT code"></a>
  <a href="ART.md"><img src="https://img.shields.io/badge/art-CC_BY_4.0-9f5f30" alt="CC BY 4.0 art"></a>
  <a href="https://charter-worlds.github.io/living-scenes/"><img src="https://img.shields.io/badge/visit-handbook-1e434c" alt="Website"></a>
</p>

**लाइव दृश्य** गॉडोट को सामान्य घड़ी प्रदान करता है। किसी दृश्य का पूर्वाभ्यास करें, उसे बीच में रोकें और किसी भी कोण से उसका निरीक्षण करें।

हवा घास तक पहुँचती है, फिर सिग्नल ध्वज तक, फिर एक पवनचक्की तक। किसी अन्य कैमरे से उसी क्षण को देखें और पवनचक्की अभी भी वहीं होगी जहाँ आपने उसे छोड़ा था। `godot --path godot res://last_post/main.tscn` के साथ लास्ट पोस्ट चलाएँ। ध्वज और पवनचक्की के बीच रोकने के लिए T दबाएँ।

![एक सेकंड के तीन-चौथाई भाग पर लास्ट पोस्ट, पवनचक्की के हिलने से पहले](docs/last-post.png)

## इसका उपयोग करें

`godot/project.godot` फ़ाइल खोलें और द साउंडिंग हाउस के लिए F5 दबाएँ। गॉडोट 4.7 सीधे उदाहरण चलाता है। npm रिलीज़ के लिए विंडोज, macOS या लिनक्स पर नोड.जेएस 24.2 या उसके बाद का संस्करण उपयोग करें।

```sh
npm install @charter-worlds/living-scenes@0.1.0
npx living-scenes node_modules/@charter-worlds/living-scenes/examples/lamp.json node_modules/@charter-worlds/living-scenes/examples/tick.json --out lamp.json
```

कंपाइलर एक गति पैकेट लिखता है। `godot/addons/living_scenes` को अपने प्रोजेक्ट में कॉपी करें और पैकेट को अपने स्वयं के पिवट से जोड़ें। वैकल्पिक `--world` इनपुट को `@ai-rpg-engine/modules@4.3.0` की आवश्यकता होती है।

## स्रोत से

```sh
npm ci --ignore-scripts
npm run verify
npm run check:scenes
```

दृश्य नियंत्रण और होस्ट घड़ी, समस्या निवारण और पुनर्प्राप्ति के लिए [ऑपरेटर गाइड](HANDBOOK.md) देखें। संस्करण 0.1.x समर्थित है।

## सुरक्षा और विश्वास

सीएलआई दृश्य, विज़िट और किसी भी वैकल्पिक स्थानीय स्नैपशॉट को पढ़ता है। यह JSON प्रिंट करता है या नामित आउटपुट फ़ाइल को बदल देता है। होस्ट गेम स्थिति का मालिक है और यह तय करता है कि कौन से नोड चल सकते हैं। उपकरणों को सामान्य फ़ाइल एक्सेस की आवश्यकता होती है। वे टेलीमेट्री के बिना ऑफ़लाइन चलते हैं और क्रेडेंशियल्स का अनुरोध नहीं करते हैं। विश्वसनीय प्रोजेक्ट और इनपुट का उपयोग करें। [सुरक्षा](SECURITY.md) देखें।

## लाइसेंस

कोड के लिए [एमआईटी](LICENSE) और कला के लिए [सीसी बीवाई 4.0](ART.md)। चार्टर वर्ल्ड्स को श्रेय दें और किसी भी बदलाव को नोट करें।

<p align="center">Built by <a href="https://mcp-tool-shop.github.io/">MCP Tool Shop</a></p>
