# Créditos de las voces

Las voces de `audio/voices/` las genera `tools/audio/gen_voces.py` con modelos de voz de
[Piper](https://huggingface.co/rhasspy/piper-voices), en local. No son grabaciones: son frases inventadas dichas con
esos modelos, y los susurros llevan además un filtro propio. Las licencias CC BY obligan a nombrar al autor si se
publica el juego: se ven dentro de él, en «Créditos» (`data/ui/credits.json`, ADR 0110). Si cambia una voz de esta
tabla, cambia también ese archivo; `tests/ui/credits_screen_test.gd` avisa si falta una. Se han dejado fuera las voces no comerciales, las de licencia desconocida y las derivadas de ellas.

| Acento | Modelo | Licencia de la voz | Origen |
|---|---|---|---|
| espanol | `es_ES-davefx-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| italiano | `it_IT-paola-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| aleman | `de_DE-thorsten-medium` | CC0 | https://github.com/thorstenMueller/Thorsten-Voice |
| frances | `fr_FR-gilles-medium` | CC0 | https://www.kaggle.com/datasets/bryanpark/french-single-speaker-speech-dataset |
| portugues | `pt_PT-tugão-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| brasileno | `pt_BR-faber-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| ruso | `ru_RU-denis-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| polaco | `pl_PL-gosia-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| checo | `cs_CZ-jirka-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| eslovaco | `sk_SK-lili-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| hungaro | `hu_HU-imre-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| rumano | `ro_RO-mihai-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| bulgaro | `bg_BG-dimitar-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| griego | `el_GR-rapunzelina-medium` | CC0 | https://www.kaggle.com/datasets/bryanpark/greek-single-speaker-speech-dataset |
| finlandes | `fi_FI-harri-medium` | CC0 | https://www.kaggle.com/bryanpark/finnish-single-speaker-speech-dataset |
| noruego | `no_NO-talesyntese-medium` | CC0 | https://www.nb.no/sprakbanken/en/resource-catalogue/oai-nb-no-sbr-15/ |
| sueco | `sv_SE-nst-medium` | CC0 | https://www.nb.no/sprakbanken/en/resource-catalogue/oai-nb-no-sbr-17/ |
| islandes | `is_IS-talromur-medium` | CC BY 4.0 | http://hdl.handle.net/20.500.12537/104 |
| holandes | `nl_NL-ronnie-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| flamenco | `nl_BE-nathalie-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| albanes | `sq_AL-edon-medium` | CC0 | https://huggingface.co/edonseki/folsh.ai |
| nepali | `ne_NP-chitwan-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| persa | `fa_IR-amir-medium` | CC0 | https://datacula.com/tts-databases |
| estadounidense | `en_US-joe-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| escoces, irlandes, indio, sudafricano, australiano, norirlandes | `en_GB-vctk-medium` | CC BY 4.0 | https://datashare.ed.ac.uk/handle/10283/3443 |
| vasco | `eu_ES-antton-medium` | CC BY 4.0 | https://huggingface.co/datasets/itzune/antton-dataset |
| ucraniano | `uk_UA-ukrainian_tts-medium` | CC0 | https://github.com/OHF-Voice/voice-datasets |
| gales | `cy_GB-bu_tts-medium` | CC0 | https://huggingface.co/datasets/techiaith/bu-tts-cy-en |
| arabe | `ar_JO-clartts-medium` | CC BY 4.0 | https://www.clartts.com/ |
| estonio | `et_EE-news-medium` | CC-BY | https://metashare.ut.ee/repository/browse/speech-corpus-of-estonian-news-sentences/37b7c5d6a0d411eebb4773db10791bcfb0c0cf788d2d4030bfaf2f2e6e55dd8d/ |
| tartaro | `tt_RU-issai_female-medium` | CC BY 4.0 | https://github.com/IS2AI/TatarTTS |
| asames | `as_IN-rasa_male-medium` | CC BY 4.0 | https://huggingface.co/datasets/ai4bharat/Rasa |
| oriya | `or_IN-rasa_female-medium` | CC BY 4.0 | https://huggingface.co/datasets/ai4bharat/Rasa |
| kazajo | `kk_KZ-issai-high` | CC-BY-4.0 | https://github.com/IS2AI/Kazakh_TTS |
| japones | `ja_JP-kokoro-medium` | CC0 | https://github.com/kaiidams/Kokoro-Speech-Dataset |

Muchos de esos modelos parten de una de estas dos voces base: `rdh` (CC0) o `hifi_tts_92` (CC BY 4.0, *Hi-Fi
Multi-Speaker English TTS Dataset*, NVIDIA Corporation).

Comprobado en su fuente el 29-dic: la ficha de Piper da BU-TTS (galés) como CC BY, pero su artículo y su página dicen
CC0. TatarTTS figura como MIT en su página y como CC BY 4.0 en la ficha de Piper: se cita igual.
