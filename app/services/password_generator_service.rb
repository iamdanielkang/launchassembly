class PasswordGeneratorService
  WORDS = %w[
    sunshine mountain elephant diamond cascade crystal emerald
    phoenix dolphin thunder rainbow horizon compass neptune
    falcon mustang glacier sapphire polaris aurora summit
    venture stellar harmony oceanic pioneer quantum
  ].freeze

  def self.generate
    word = WORDS.sample
    "#{word.capitalize}11!22"
  end
end
