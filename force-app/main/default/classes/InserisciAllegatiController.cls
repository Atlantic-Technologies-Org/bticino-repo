global class InserisciAllegatiController {

global String PageContents{ get; set; }
global String richiestaResoId{ get; set {
    UpdateContents(value);
} }

public void UpdateContents(String richiestaResoId)
{
    try {
        PageReference pageRef = Page.StampaRichReso;
        pageRef.getParameters().put('Id', richiestaResoId);
        pageRef.getParameters().put('notPdf', 'true');

        PageContents = pageRef.getContent().toString();

    } catch(exception ex) {
      system.debug('eccezione ' + ex);
        PageContents = 'Si è verificato un errore. Per favore, contatta un amministratore ' + ex;
    }
}
}