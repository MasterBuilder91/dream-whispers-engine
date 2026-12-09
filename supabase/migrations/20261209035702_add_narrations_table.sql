-- Create narrations table for classical Islamic scholarly narrations and references
CREATE TABLE public.narrations (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  narrator TEXT NOT NULL,
  narrator_ar TEXT,
  text_ar TEXT NOT NULL,
  text_en TEXT,
  chain_of_transmission TEXT,
  topic TEXT,
  source_book TEXT,
  tags TEXT[],
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable Row Level Security (public read access)
ALTER TABLE public.narrations ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Narrations are publicly readable"
  ON public.narrations
  FOR SELECT
  USING (true);

CREATE POLICY "Admins can insert narrations"
  ON public.narrations
  FOR INSERT
  TO authenticated
  WITH CHECK (public.is_admin(auth.uid()));

CREATE POLICY "Admins can update narrations"
  ON public.narrations
  FOR UPDATE
  TO authenticated
  USING (public.is_admin(auth.uid()));

CREATE POLICY "Admins can delete narrations"
  ON public.narrations
  FOR DELETE
  TO authenticated
  USING (public.is_admin(auth.uid()));

GRANT SELECT ON public.narrations TO anon, authenticated;
GRANT ALL ON public.narrations TO service_role;

-- Full-text search index on Arabic text
CREATE INDEX idx_narrations_ar_fts
  ON public.narrations
  USING GIN (to_tsvector('simple', coalesce(narrator_ar,'') || ' ' || coalesce(text_ar,'')));

CREATE INDEX idx_narrations_narrator ON public.narrations (narrator);
CREATE INDEX idx_narrations_topic ON public.narrations (topic);
CREATE INDEX idx_narrations_tags ON public.narrations USING GIN (tags);

-- Insert the Ka'b al-Ahbar narration on the origin of Arabic language
INSERT INTO public.narrations
  (narrator, narrator_ar, text_ar, topic, tags)
VALUES
  (
    'Ka''b al-Ahbar',
    'كعب الأحبار',
    'أول من تكلم بالعربية جبريل -عليه السلام-، وهو الذي ألقاها على لسان نوح -عليه السلام-، ثم ألقاها نوح على لسان ابنه',
    'origin_of_arabic',
    ARRAY['arabic', 'jibreel', 'nuh', 'language', 'kaab_al_ahbar']
  );
