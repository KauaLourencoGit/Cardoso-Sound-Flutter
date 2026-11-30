# Cardoso Sound — Flutter App

Aplicativo mobile de streaming musical inspirado no Spotify e no protótipo **Cardoso Sound** (Figma), desenvolvido em **Flutter** com foco em execução fluida em **Android Emulator / iOS Simulator**, reprodução real de áudio (`just_audio`), consumo da [`cardoso-sound-api`](https://github.com/cardosofiles/cardoso-sound-api) com fallback automático em memória e **CRUD completo de Playlists** via `Provider`.

---

## Estrutura de Pastas

```text
lib/
├── main.dart                           # Entry point, SystemChrome e MultiProvider
├── core/
│   ├── constants/api_constants.dart    # Base URL (10.0.2.2 no Android / localhost no iOS) e rotas
│   ├── theme/app_colors.dart           # Paleta Dark Mode + Laranja Cardoso + Verde Spotify + Gêneros
│   ├── theme/app_theme.dart            # ThemeData dark completo
│   └── utils/duration_formatter.dart   # Formatação de tempo (0:38 / -1:18)
├── models/
│   ├── artist.dart                     # Modelo compatível com /api/v1/artists
│   ├── song.dart                       # Modelo compatível com /api/v1/tracks
│   └── playlist.dart                   # Modelo de Playlist para o CRUD
├── services/
│   ├── api_service.dart                # Cliente HTTP (Fastify 5 + Better Auth) + fallback automático
│   └── mock_catalog_data.dart          # Catálogo mockado com streams MP3 reais (SoundHelix)
├── providers/
│   ├── catalog_provider.dart           # Catálogo, artistas favoritos, curtidas e histórico
│   ├── audio_provider.dart             # Player global (just_audio), fila, seek, shuffle, repeat
│   └── playlist_provider.dart          # CRUD completo de Playlists (Create, Read, Update, Delete)
├── widgets/
│   ├── cardoso_logo.dart               # Logo CS com onda sonora (CustomPainter)
│   ├── artwork_image.dart              # Capas resilientes com fallback gradiente
│   ├── mini_player.dart                # Mini-Player persistente sobre a BottomNavigationBar
│   ├── song_tile.dart                  # Item de faixa com indicador verde na música ativa
│   ├── playlist_card.dart              # Cards da Home (carrossel + grade 2x3)
│   ├── playlist_form_sheet.dart        # ModalBottomSheet de criação e edição de Playlist
│   └── add_songs_sheet.dart            # ModalBottomSheet para adicionar/remover faixas na Playlist
└── screens/
    ├── splash_login_screen.dart        # Tela 1 do Figma (colagem, logo CS, Cadastre-se, Entrar)
    ├── artist_picker_screen.dart       # Tela 2 do Figma (escolha 3+ artistas favoritos)
    ├── main_shell_screen.dart          # BottomNavigationBar + Mini-Player persistente
    ├── home_screen.dart                # Saudação dinâmica, grade 2x3 e carrosséis horizontais
    ├── search_screen.dart              # Busca em tempo real + cards coloridos por gênero
    ├── library_screen.dart             # Tela 5 do Figma + Hub do CRUD de Playlists
    ├── playlist_detail_screen.dart     # Tela 3 do Figma (detalhes, play, editar, excluir, faixas)
    ├── liked_songs_screen.dart         # Lista de Músicas Curtidas
    └── full_player_screen.dart         # Tela 4 do Figma (Hero art, seek, controles, Lyrics laranja)
```

---

## Como Rodar no Emulador Mobile

1. **Garanta os arquivos nativos da plataforma (se ainda não gerados na máquina com Flutter SDK):**
   ```bash
   flutter create --platforms=android,ios --org com.cardoso .
   ```
   > Obs.: Após rodar o comando acima (caso necessário), confirme que `android/app/src/main/AndroidManifest.xml` mantém `INTERNET` e `android:usesCleartextTraffic="true"` (já configurados neste repositório).

2. **Instale as dependências:**
   ```bash
   flutter pub get
   ```

3. **Execute os testes unitários do CRUD:**
   ```bash
   flutter test
   ```

4. **Execute no Android Emulator ou iOS Simulator:**
   ```bash
   flutter run
   ```

---

## Integração com a `cardoso-sound-api`

- **Android Emulator:** conecta automaticamente em `http://10.0.2.2:3000`.
- **iOS Simulator / Desktop:** conecta automaticamente em `http://localhost:3000`.
- **URL personalizada (ex: dispositivo físico na mesma rede Wi-Fi):**
  ```bash
  flutter run --dart-define=API_URL=http://192.168.0.15:3000
  ```
- **Fallback automático:** caso a API local não esteja rodando no momento da apresentação ou dê timeout (`4s`), o `ApiService` captura a exceção sem travar o app e carrega automaticamente o catálogo mockado (`MockCatalogData`) com streams MP3 públicos reais do SoundHelix.
