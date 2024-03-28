/**
*
* Autore:      Carmine Barbuto
* Data:        18/02/2011
* Descrizione: Classe per la gestione del caricamento veloce di più file
*              sul Content.
*
**/
public class MultiUploadController {
    
    public List<String>         files       {get; set;}
    public Map<String,String>   docMap      {get; set;}
    public ContentVersion       content     {get; set;}
    public Case                 ticket      {get; set;}
    public String               caseID      {get; set;}
    public String               toRemove    {get; set;}
    public ContentWorkspace     wspace      {get; set;}
    public Boolean              dupError    {get; set;}         
    
    public MultiUploadController()
    {
        Email__c e  = Email__c.getInstance();
        caseID      = ApexPages.currentPage().getParameters().get('caseId');
        files       = new List<String>();
        docMap      = new Map<String,String>();
        content     = new ContentVersion();
        ticket      = [SELECT Id, CaseNumber FROM Case WHERE Id =: caseID];
        wspace      = [SELECT Id, Name FROM ContentWorkspace WHERE Name =: e.NomeWorkspaceBIC__c];
        dupError    = false;
    }
    
    /** AGGIUNTO UN CONTENUTO **/
    public Pagereference addContent()
    {
        if (content.PathOnClient != null)
        {
            // Controllo di non inserire due volte lo stesso documento
            Boolean duplicate = false;
            dupError = false;
            for (String curr:files)
            {
                if (curr == ticket.CaseNumber + ' - ' + content.PathOnClient) 
                {
                    duplicate = true;
                    dupError = true;    
                }
            }
            if (!duplicate)
            {
                ContentVersion temp = new ContentVersion();
                temp = content.clone();
                temp.Content_Caso__c = ticket.Id;
                temp.PathOnClient = ticket.CaseNumber + ' - ' + temp.PathOnClient;
                temp.FirstPublishLocationId = wspace.Id;
                files.add(temp.PathOnClient);
                insert temp;
                docMap.put(temp.PathOnClient, temp.Id);
                
            }
            content = new ContentVersion();
        }
        return null;
    }
    
    /** RIMUOVO UN CONTENUTO **/
    public Pagereference removeContent()
    {
        Integer i = 0;
        for (String curr:files)
        {
            if (curr == toRemove) break;
            else i ++;
        }
        // Cancello ContentDocument
        ContentVersion  v = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:docMap.get(toRemove)];
        ContentDocument d = new ContentDocument(Id = v.ContentDocumentId);
        delete d;
        // Rimuovo il documento dalla lista
        files.remove(i);

        return null;
    }
    
    /**RITORNO ALLA PAGINA DEL CASO**/
    public Pagereference backToCase()
    {
        Pagereference pageCS = new Pagereference('/' + caseID);
        return pageCS;
    }
}