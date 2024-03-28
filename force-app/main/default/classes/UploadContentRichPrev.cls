/*
*   Autore:         Andrea Borsani
*   Data creazione: 16/07/2012
*   Descrizione:    Carica i contenuti relativi alla richiesta preventivo   
*
*/
public class UploadContentRichPrev {

    public List<String>             files       {get; set;}
    public Map<String,String>       docMap      {get; set;}
    public ContentVersion           content     {get; set;}
    
    //public Z_RichiestaPreventivo__c richPrev    {get; set;}   /*Dario Buitta 2023-09-07 Pulizia
    public Z_Offerta__c             off         {get; set;}
    String                          objId       {get; set;}
    
    public String                   toRemove    {get; set;}
    public ContentWorkspace         wspace      {get; set;}
    public boolean                  dupError    {get; set;}
    
    //boolean                         isRichPrev  {get; set;}   /*Dario Buitta 2023-09-07 Pulizia
    
    public boolean                  isError     {get; set;}
    
    public blob                     fileFittizio        {get; set;}
    public boolean                  flagFileFittizio    {get; set;}
    public id                       cvId                {get; set;}
    public String                   urlForFileFittizio  {get; set;}

    public boolean                  showDocRiservati    {get; set;}
    
    boolean isOffTerziari, isTerzAlb, isTerzOsp, isTerzGen, isAddDocRiservato;
    
    List<ContentWorkspace> 			listWSpaceTerz;
    
    public UploadContentRichPrev(ApexPages.StandardController stdCtrl){
        
        flagFileFittizio = false;
        SObject sobj = stdCtrl.getRecord();
        objId       = stdCtrl.getId();
        
        showDocRiservati    = false;
        isAddDocRiservato   = false;

        /*Dario Buitta 2023-09-07 Pulizia
        if(sObj instanceOf Z_RichiestaPreventivo__c){
            
            //25/06/2018:ABorsani: sostituito campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
            richPrev    = [SELECT Id, Name, Z_Area__c //Z_Region__c 
                           FROM Z_RichiestaPreventivo__c 
                           WHERE id= :objId];
            
        }else*/
            //31/07/2014:ABorsani:aggiunto campo Z_Tipo__c per gestione terziario
            //25/06/2018:ABorsani: sostituito campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
            off         = [SELECT Id,Name,
                //Z_Richiesta_Preventivo__c,    /*Dario Buitta 2023-09-07 Pulizia
                                  Z_Area__c, //Z_Region__c,
                                  //Z_Richiesta_Preventivo__r.Name, /*Dario Buitta 2023-09-07 Pulizia
                                  Z_Tipo__c
                           FROM Z_Offerta__c
                           where id= :objId];
        
        //isRichPrev  	= richPrev!=null;   /*Dario Buitta 2023-09-07 Pulizia
        isOffTerziari 	= off.Z_Tipo__c==Cost.RP_SISTEMA_TERZIARI; //(!isRichPrev && off.Z_Tipo__c==Cost.RP_SISTEMA_TERZIARI); /*Dario Buitta 2023-09-07 Pulizia
        isTerzAlb 		= off.Z_Tipo__c=='Terziario Alberghiero'; //(!isRichPrev && off.Z_Tipo__c=='Terziario Alberghiero'); /*Dario Buitta 2023-09-07 Pulizia
        isTerzOsp 		= off.Z_Tipo__c=='Terziario Ospedaliero'; //(!isRichPrev && off.Z_Tipo__c=='Terziario Ospedaliero');    /*Dario Buitta 2023-09-07 Pulizia
        isTerzGen 		= off.Z_Tipo__c=='Terziario Generico'; // (!isRichPrev && off.Z_Tipo__c=='Terziario Generico'); /*Dario Buitta 2023-09-07 Pulizia
        
        RichPrevCost__c rpcCS = RichPrevCost__c.getInstance();
        
        //25/06/2018:ABorsani: sostituito campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
        //String region = (isRichPrev? richPrev.Z_Region__c : off.Z_Region__c);
        String region = off.Z_Area__c;//(isRichPrev? richPrev.Z_Area__c : off.Z_Area__c); /*Dario Buitta 2023-09-07 Pulizia
        //
        
        List<ContentWorkspace> listWspace = Util_Content.getAreaLavoroPrev(rpcCS, region);
        
        listWSpaceTerz = Util_Content.getAreaLavoroPrev(rpcCS, (isOffTerziari?Cost.RP_SISTEMA_TERZIARI:
                                                               (isTerzAlb?'Terziario Alberghiero': 
                                                               (isTerzOsp?'Terziario Ospedaliero':
                                                               (isTerzGen?'Terziario Generico':null)) )));
        
        if(listWspace.isEmpty()){
            
            isError = true;   
            SystemMessage.messageError('Nessuna area di lavoro disponibile per la region ['+ region+
                                        ']. Contattare l\'amministratore del sistema');
        }else{
            
            isError = false;
            wspace =listWspace[0];  
        }
        
        if(isOffTerziari || isTerzAlb || isTerzOsp || isTerzGen){
            
            List<UserRole> listUR = [select id, Name
                                     from UserRole
                                     where id =:UserInfo.getUserRoleId()];
            boolean isFTC = false;
            if(!listUR.isEmpty()){
                
                //L'accesso alla cartella del terziario è consentita per gli utenti NON FTC
                isFTC = listUR[0].Name.startsWith(Cost.FTC_STARTS_WITH);
                System.debug('DDD ' + isFTC);
                if(!isFTC) {
                    if(listWSpaceTerz.isEmpty()) {
                        SystemMessage.messageError('Non esiste l\'area di lavoro per il pulsante "Documenti Riservati".'
                            + 'Contattare l\'amministratore del sistema.');
                    }else{showDocRiservati = true;}
                }
            }
        }
        
        files       = new List<String>();
        docMap      = new Map<String,String>();
        content     = new ContentVersion(); 
        dupError    = false;
        
    }
    
    /** AGGIUNTO UN CONTENUTO **/
    public void addContent()
    {
        if (content.PathOnClient != null)
        {
            
            // Controllo di non inserire due volte lo stesso documento
            Boolean duplicate = false;
            dupError = false;
            String fileName = off.Name //(isRichPrev? richPrev.Name : off.Z_Richiesta_Preventivo__r.Name) /*Dario Buitta 2023-09-07 Pulizia
                + ' - ' + content.PathOnClient;
            
            for (String file:files){
                
                if (file == fileName ){
                    
                    duplicate = true;
                    dupError = true;    
                    break;
                }
            }
            
            if (!duplicate){
                
                ContentVersion cv           = content.clone();
                //cv.Z_RichiestaPreventivo__c = isRichPrev? richPrev.Id : off.Z_Richiesta_Preventivo__c;    /*Dario Buitta 2023-09-07 Pulizia
                cv.Z_Offerta__c             = off.Id;   //isRichPrev? null : off.Id;  /*Dario Buitta 2023-09-07 Pulizia
                cv.PathOnClient             = fileName;
                cv.FirstPublishLocationId   = wspace.Id;
                insert cv;
                
                files.add(cv.PathOnClient);
                
                docMap.put(cv.PathOnClient, cv.Id);
            }
            
            content = new ContentVersion();
        }

    }
    
    // *** RIMUOVO UN CONTENUTO ***
    public void removeContent(){
    	
        Integer i = 0;
        for (String file : files){
        	
            if (file == toRemove) break;
            else i ++;
        }
        
        // Cancello ContentDocument
        ContentVersion  v = [SELECT ContentDocumentId 
                             FROM ContentVersion 
                             WHERE Id =:docMap.get(toRemove)];
                             
        delete new ContentDocument(Id = v.ContentDocumentId);
        
        // Rimuovo il documento dalla lista
        files.remove(i);

    }
    
    //31/07/2014:ABorsani:aggiunto metodo che redirige l'utente nella cartella del terziario
    public void addFileRiservato(){
        
        isAddDocRiservato = true;
        addFileOver10m();
        isAddDocRiservato = false;
    }
    
    // AF:03.12.2013 - Carica File > 10m
    public void addFileOver10m(){
                
        // Carico il file fittizio in Content
        ContentVersion cv           = content.clone();
        //cv.Z_RichiestaPreventivo__c = isRichPrev? richPrev.Id : off.Z_Richiesta_Preventivo__c;    /*Dario Buitta 2023-09-07 Pulizia
        cv.Z_Offerta__c             = off.Id; //isRichPrev? null : off.Id;  /*Dario Buitta 2023-09-07 Pulizia
        cv.PathOnClient             = off.Name;//(isRichPrev? richPrev.Name : off.Z_Richiesta_Preventivo__r.Name);
        //31/07/2014:ABorsani: gestione terziario
        cv.title                    = cv.PathOnClient+' - File Over 10m';
        cv.VersionData              = Blob.ValueOf('X');  //Blob.toPdf('X');
        cv.FirstPublishLocationId   = isAddDocRiservato && showDocRiservati?  listWSpaceTerz[0].Id:  wspace.Id;
        //cv.ReasonForChange          = 'Prova';
        insert cv;
        
        // Variabili per apertura del file fittizio in modo che l'utente possa caricarvi quello vero come 'Nuova Versione'
        cvId 				= cv.Id;
        flagFileFittizio 	= true;   
        urlForFileFittizio 	= URL.getSalesforceBaseUrl().toExternalForm() + '/';
    }


}