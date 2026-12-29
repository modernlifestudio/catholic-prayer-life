import 'ui_copy.dart';

/// Monthly and lifetime purchase wording, in every app language.
class SubscriptionStrings {
  const SubscriptionStrings._();
  static String t(String key, [String? price]) =>
      (strings[UiCopy.code]?[key] ?? strings['en']![key]!).replaceAll(
        '{0}',
        price ?? '',
      );
  static const Map<String, Map<String, String>> strings = {
    "en": {
      "lifetime": "Lifetime: {0}, paid once. Yours for good. No ads.",
      "lifetimeNoPrice": "Lifetime: paid once. Yours for good. No ads.",
      "monthly": "Prayer Life Complete Monthly · {0}/month",
      "monthlyNoPrice": "Prayer Life Complete Monthly",
      "unavailable":
          "The monthly subscription is not available right now. Please try again later.",
      "terms":
          "{0} per month for Prayer Life Complete. Payment is charged to your Apple Account when you confirm the purchase. The subscription renews automatically each month at the same price unless you cancel at least 24 hours before the end of the current period. Renewal is charged within 24 hours before the current period ends. Manage or cancel it at any time in your App Store account settings.",
      "termsNoPrice":
          "Prayer Life Complete Monthly is a monthly subscription. Payment is charged to your Apple Account when you confirm the purchase. The subscription renews automatically each month unless you cancel at least 24 hours before the end of the current period. Renewal is charged within 24 hours before the current period ends. Manage or cancel it at any time in your App Store account settings.",
      "active": "Your monthly subscription is active.",
      "cancel":
          "Buying the lifetime option does not cancel a monthly subscription. Cancel it in your App Store account settings to avoid further charges.",
      "manage": "Manage subscription",
      "eula": "Terms of Use",
      "privacy": "Privacy Policy",
      "linkFailed": "The link could not be opened. Please try again later.",
    },
    "es": {
      "lifetime":
          "De por vida: {0}, un solo pago. Tuyo para siempre. Sin anuncios.",
      "lifetimeNoPrice":
          "De por vida: un solo pago. Tuyo para siempre. Sin anuncios.",
      "monthly": "Prayer Life Complete Mensual · {0}/mes",
      "monthlyNoPrice": "Prayer Life Complete Mensual",
      "unavailable":
          "La suscripción mensual no está disponible en este momento. Inténtalo de nuevo más tarde.",
      "terms":
          "{0} al mes por Prayer Life Complete. El pago se carga a tu cuenta de Apple al confirmar la compra. La suscripción se renueva automáticamente cada mes al mismo precio, salvo que la canceles al menos 24 horas antes del final del período actual. La renovación se cobra dentro de las 24 horas anteriores al final del período actual. Puedes gestionarla o cancelarla en cualquier momento en los ajustes de tu cuenta de App Store.",
      "termsNoPrice":
          "Prayer Life Complete Mensual es una suscripción mensual. El pago se carga a tu cuenta de Apple al confirmar la compra. La suscripción se renueva automáticamente cada mes, salvo que la canceles al menos 24 horas antes del final del período actual. La renovación se cobra dentro de las 24 horas anteriores al final del período actual. Puedes gestionarla o cancelarla en cualquier momento en los ajustes de tu cuenta de App Store.",
      "active": "Tu suscripción mensual está activa.",
      "cancel":
          "Comprar la opción de por vida no cancela la suscripción mensual. Cancélala en los ajustes de tu cuenta de App Store para evitar nuevos cobros.",
      "manage": "Gestionar suscripción",
      "eula": "Condiciones de uso",
      "privacy": "Política de privacidad",
      "linkFailed": "No se pudo abrir el enlace. Inténtalo de nuevo más tarde.",
    },
    "fr": {
      "lifetime":
          "À vie : {0}, en un seul paiement. À vous pour toujours. Sans publicité.",
      "lifetimeNoPrice":
          "À vie : un seul paiement. À vous pour toujours. Sans publicité.",
      "monthly": "Prayer Life Complete Mensuel · {0}/mois",
      "monthlyNoPrice": "Prayer Life Complete Mensuel",
      "unavailable":
          "L’abonnement mensuel n’est pas disponible pour le moment. Veuillez réessayer plus tard.",
      "terms":
          "{0} par mois pour Prayer Life Complete. Le paiement est débité de votre compte Apple à la confirmation de l’achat. L’abonnement se renouvelle automatiquement chaque mois au même prix, sauf si vous l’annulez au moins 24 heures avant la fin de la période en cours. Le renouvellement est débité dans les 24 heures précédant la fin de la période en cours. Vous pouvez le gérer ou l’annuler à tout moment dans les réglages de votre compte App Store.",
      "termsNoPrice":
          "Prayer Life Complete Mensuel est un abonnement mensuel. Le paiement est débité de votre compte Apple à la confirmation de l’achat. L’abonnement se renouvelle automatiquement chaque mois, sauf si vous l’annulez au moins 24 heures avant la fin de la période en cours. Le renouvellement est débité dans les 24 heures précédant la fin de la période en cours. Vous pouvez le gérer ou l’annuler à tout moment dans les réglages de votre compte App Store.",
      "active": "Votre abonnement mensuel est actif.",
      "cancel":
          "L’achat à vie n’annule pas l’abonnement mensuel. Annulez-le dans les réglages de votre compte App Store pour éviter d’autres prélèvements.",
      "manage": "Gérer l’abonnement",
      "eula": "Conditions d’utilisation",
      "privacy": "Politique de confidentialité",
      "linkFailed":
          "Impossible d’ouvrir le lien. Veuillez réessayer plus tard.",
    },
    "pt": {
      "lifetime":
          "Vitalício: {0}, pagamento único. Seu para sempre. Sem anúncios.",
      "lifetimeNoPrice":
          "Vitalício: pagamento único. Seu para sempre. Sem anúncios.",
      "monthly": "Prayer Life Complete Mensal · {0}/mês",
      "monthlyNoPrice": "Prayer Life Complete Mensal",
      "unavailable":
          "A subscrição mensal não está disponível neste momento. Tente novamente mais tarde.",
      "terms":
          "{0} por mês pelo Prayer Life Complete. O pagamento é cobrado na sua conta Apple quando confirma a compra. A subscrição renova-se automaticamente todos os meses ao mesmo preço, exceto se a cancelar pelo menos 24 horas antes do fim do período atual. A renovação é cobrada nas 24 horas anteriores ao fim do período atual. Pode gerir ou cancelar a subscrição a qualquer momento nas definições da sua conta da App Store.",
      "termsNoPrice":
          "O Prayer Life Complete Mensal é uma subscrição mensal. O pagamento é cobrado na sua conta Apple quando confirma a compra. A subscrição renova-se automaticamente todos os meses, exceto se a cancelar pelo menos 24 horas antes do fim do período atual. A renovação é cobrada nas 24 horas anteriores ao fim do período atual. Pode gerir ou cancelar a subscrição a qualquer momento nas definições da sua conta da App Store.",
      "active": "A sua subscrição mensal está ativa.",
      "cancel":
          "A compra da opção vitalícia não cancela a subscrição mensal. Cancele-a nas definições da sua conta da App Store para evitar novas cobranças.",
      "manage": "Gerir subscrição",
      "eula": "Termos de utilização",
      "privacy": "Política de privacidade",
      "linkFailed":
          "Não foi possível abrir a ligação. Tente novamente mais tarde.",
    },
    "it": {
      "lifetime":
          "A vita: {0}, un solo pagamento. Tuo per sempre. Nessuna pubblicità.",
      "lifetimeNoPrice":
          "A vita: un solo pagamento. Tuo per sempre. Nessuna pubblicità.",
      "monthly": "Prayer Life Complete Mensile · {0}/mese",
      "monthlyNoPrice": "Prayer Life Complete Mensile",
      "unavailable":
          "L’abbonamento mensile non è disponibile al momento. Riprova più tardi.",
      "terms":
          "{0} al mese per Prayer Life Complete. Il pagamento viene addebitato sul tuo account Apple alla conferma dell’acquisto. L’abbonamento si rinnova automaticamente ogni mese allo stesso prezzo, salvo annullamento almeno 24 ore prima della fine del periodo corrente. Il rinnovo viene addebitato nelle 24 ore precedenti la fine del periodo corrente. Puoi gestire o annullare l’abbonamento in qualsiasi momento nelle impostazioni del tuo account App Store.",
      "termsNoPrice":
          "Prayer Life Complete Mensile è un abbonamento mensile. Il pagamento viene addebitato sul tuo account Apple alla conferma dell’acquisto. L’abbonamento si rinnova automaticamente ogni mese, salvo annullamento almeno 24 ore prima della fine del periodo corrente. Il rinnovo viene addebitato nelle 24 ore precedenti la fine del periodo corrente. Puoi gestire o annullare l’abbonamento in qualsiasi momento nelle impostazioni del tuo account App Store.",
      "active": "Il tuo abbonamento mensile è attivo.",
      "cancel":
          "L’acquisto a vita non annulla l’abbonamento mensile. Annullalo nelle impostazioni del tuo account App Store per evitare ulteriori addebiti.",
      "manage": "Gestisci abbonamento",
      "eula": "Condizioni d’uso",
      "privacy": "Informativa sulla privacy",
      "linkFailed": "Impossibile aprire il link. Riprova più tardi.",
    },
  };
}
