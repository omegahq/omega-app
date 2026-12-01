# Question images

How a question's picture gets from the product sheet to the screen.

## Model

- Sheet column `image_main_id` becomes `payload.imageId`, the stable key of
  the picture. The Assets sheet maps it to a Google Drive link, kept as
  `payload.imageUrl` for reference only. The app never loads a Drive link.
- The picture itself lives in the public Storage bucket `question-images`
  (migration `20261201000007_question_images.sql`), as `<imageId>.<jpg|png|webp>`,
  at most 5 MB. `payload.imagePath` is that object name.
- Public read, admin-only write (`public.is_admin()`). The pictures are app
  content and a public bucket lets the CDN cache them.
- A row with an `imageId` but no `imagePath` is "waiting for its picture". It
  is never served to players (`bankPayloadServable`), so a question built
  around a picture cannot appear without it.

## Admin editor

Settings > question bank. Each row shows its picture, or a "Needs picture"
badge, and a "Needs picture (N)" filter lists what is left. In the editor,
"Choose picture" picks a JPEG, PNG or WebP (checked by file signature and
size), uploads it on Save as `<imageId>.<ext>` (a replaced picture keeps its
name), and sets `imagePath`. "Remove picture" clears `imagePath` and leaves
the object in the bucket.

## In the game

`QuestionImage` (features/exercise/presentation/widgets) renders a picture
from `imagePath`: a fixed-height box while loading, a fade-in, and a message
with a Retry button on failure. Caching is Flutter's in-memory image cache
plus the bucket's one day Cache-Control. There is no disk cache. Use
`precacheQuestionImage` for the next question. Today only the reasoning game
reads the bank, so it is the only game that shows these pictures.

## Bulk upload

```
export SUPABASE_URL=https://<ref>.supabase.co
export SUPABASE_SERVICE_ROLE_KEY=<service role key>     # Supabase > Settings > API
python3 tool/sync_question_images.py --sheet '<sheet url>' \
    --overrides tool/question_image_overrides.csv --dry-run
python3 tool/sync_question_images.py --sheet '<sheet url>' \
    --overrides tool/question_image_overrides.csv
```

The sheet and each Drive file must be shared as "Anyone with the link". The
script downloads every picture (including Drive's virus scan page for bigger
files), checks type and size, uploads it, sets `imagePath` on matching rows,
and turns a row on when it was off only for want of a picture. It is safe to
re-run, it skips finished work, and it never turns back on a row an admin
switched off. `--dry-run` downloads and checks but changes nothing.
`--only id1,id2`, `--force` and `--no-activate` are also available.
The service-role key bypasses RLS. Keep it in your shell, never in the app,
a dart-define or git.

`tool/question_image_overrides.csv` fixes sheet mistakes: it replaces or adds
`image_id,drive_link` rows. The sheet lists `ps_c_m_weigh_balance_01` twice
with different files. One is the mango and guava scale (row 50) and the other
is the koshary stall (row 35, whose id `ps_c_m_koshary_01` has no link), so the
file maps those two ids. Check it against the pictures, then edit or delete it.

Tests: `python3 -m unittest tool/test_sync_question_images.py` (fake Drive and
Supabase on localhost).
