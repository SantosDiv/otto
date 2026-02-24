module CurrencyHelper
	def brl_amount_from_cents(cents)
		return nil if cents.blank?

		number_with_precision(cents.to_f / 100.0, precision: 2, separator: ",", delimiter: ".")
	end

	def brl_currency_from_cents(cents, fallback: "-")
		return fallback if cents.blank?

		number_to_currency(cents.to_f / 100.0, unit: 'R$', locale: :"pt-BR")
	end
end
