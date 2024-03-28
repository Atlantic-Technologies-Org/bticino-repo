/**
* Emanuele Martini
* Data: 4 Dicembre 2009
**/ 

public class SelezioneArticoliMO 
{
	String idTrattativa;
    public Trattativa__c trattativa{get; set;}  
    
    public List<Product2> macrofamiglie{get; set;}
    public List<Product2> famiglie{get; set;}
    public List<Product2> gruppi{get; set;}
    public List<Product2> sottogruppi{get; set;}
    public List<Product2> articoli{get; set;}
    
    public String nomeMacrofamiglia{get; set;}
    public String nomeFamiglia{get; set;}
    public String nomeGruppo{get; set;}
    public String nomeSottogruppo{get; set;}
    
    public String idMacrofamiglia{get; set;}
    public String idFamiglia{get; set;}
    public String idGruppo{get; set;}
    public String idSottogruppo{get; set;}
    
    public ExtendedList extList{get;set;}
    public Integer indexArt{get;set;}
	public String coloreTrattativaScuro{get;set;}
	public String coloreiconaTrattativa{get;set;}
	public String iconaTrattativa{get;set;}
    
    public SelezioneArticoliMO(){
        try{   
            idTrattativa = ApexPages.currentPage().getParameters().get('idTrattativa');
        	coloreTrattativaScuro = Cost.coloreTrattativaScuro;
        	coloreiconaTrattativa = Cost.coloreiconaTrattativa;
			iconaTrattativa = Cost.iconaTrattativa;
            
            if(trattativa==null){
                trattativa = [SELECT Id, Name,Cliente__c,OwnerId, Tipo_Trattativa__c, Canale__c, Famiglia_Articolo__c,GG_Punto_Vendita__c,Sede_Invio_MO_NC__c
                              FROM Trattativa__c WHERE Id=:idTrattativa];//Pricebook2Id
            }

        }
        catch(Exception e){SystemMessage.controllerError('SelezioneArticoliMO', e);}
    }
    
    /*************************************
    * INIZIO Funzioni di ricerca prodotto
    **************************************/
    
    public List<Product2> getMacroFam(){
        try{
            if(macrofamiglie==null){       
                macrofamiglie = [SELECT p.Z_Selezionato__c, p.Z_Sconto_listino_GG__c, p.Z_MDN__c, p.Z_Sottogruppo__c, p.RecordTypeId, p.Z_Quantit_confezione__c, p.ProductCode, p.Name, p.Z_Macrofamiglia__c, p.IsActive, p.Id, p.Z_Gruppo__c, p.Z_Squadra__c, p.Description, p.Z_Costo_Produzione__c, p.RecordType.Name 
                                 FROM Product2 p
                                 WHERE p.RecordTypeId=:Cost.RECORD_TYPE_MACROFAMIGLIA and p.IsActive=true
                                 ORDER BY p.Name];
            }
            return macrofamiglie;
        }
        catch(Exception e){SystemMessage.controllerError('SelezioneArticoliMO', e);}
        return null;
    }
    
    public PageReference findFamiglie(){
        try{
            if(idMacrofamiglia != ApexPages.currentPage().getParameters().get('idMacrofamiglia')){
                famiglie = [SELECT p.Z_Selezionato__c, p.Z_Sconto_listino_GG__c, p.Z_MDN__c, p.Z_Sottogruppo__c, p.RecordTypeId, p.Z_Quantit_confezione__c, p.ProductCode, p.Name, p.Z_Macrofamiglia__c, p.IsActive, p.Id, p.Z_Gruppo__c, p.Z_Squadra__c, p.Description, p.Z_Costo_Produzione__c, p.RecordType.Name
                            FROM Product2 p
                            WHERE p.RecordTypeId=:Cost.RECORD_TYPE_SQUADRA and p.Z_Macrofamiglia__c=:ApexPages.currentPage().getParameters().get('idMacrofamiglia') and p.IsActive=true
                            ORDER BY p.Name];                
                
                idMacrofamiglia = ApexPages.currentPage().getParameters().get('idMacrofamiglia');
                nomeMacrofamiglia = ApexPages.currentPage().getParameters().get('nomeMacrofamiglia');
            }
            
            return Page.ArtMO_SelFam;
        }
        catch(Exception e){return SystemMessage.controllerError('SelezioneArticoliMO', e);}
        return null; 
    }
    
    public PageReference findGruppi(){
        try{
            if(idFamiglia != ApexPages.currentPage().getParameters().get('idFamiglia')){
                gruppi = [SELECT p.Z_Selezionato__c, p.Z_Sconto_listino_GG__c, p.Z_MDN__c, p.Z_Sottogruppo__c, p.RecordTypeId, p.Z_Quantit_confezione__c, p.ProductCode, p.Name, p.Z_Macrofamiglia__c, p.IsActive, p.Id, p.Z_Gruppo__c, p.Z_Squadra__c, p.Description, p.Z_Costo_Produzione__c, p.RecordType.Name
                            FROM Product2 p
                            WHERE p.RecordTypeId=:Cost.RECORD_TYPE_GRUPPO and p.Z_Squadra__c=:ApexPages.currentPage().getParameters().get('idFamiglia') and p.IsActive=true
                            ORDER BY p.Name];                
                
                idFamiglia = ApexPages.currentPage().getParameters().get('idFamiglia');
                nomeFamiglia = ApexPages.currentPage().getParameters().get('nomeFamiglia');
            }
            
            return Page.ArtMO_SelGrup;
        }
        catch(Exception e){ return SystemMessage.controllerError('SelezioneArticoliMO', e);}
        return null; 
    }
    
    public PageReference findSottogruppi(){
        try{
            if(idGruppo != ApexPages.currentPage().getParameters().get('idGruppo')){
                sottogruppi = [SELECT p.Z_Selezionato__c, p.Z_Sconto_listino_GG__c, p.Z_MDN__c, p.Z_Sottogruppo__c, p.RecordTypeId, p.Z_Quantit_confezione__c,p.ProductCode, p.Name, p.Z_Macrofamiglia__c, p.IsActive, p.Id, p.Z_Gruppo__c, p.Z_Squadra__c, p.Description, p.Z_Costo_Produzione__c, p.RecordType.Name
                                FROM Product2 p
                                WHERE p.RecordTypeId=:Cost.RECORD_TYPE_SOTTOGRUPPO and p.Z_Gruppo__c=:ApexPages.currentPage().getParameters().get('idGruppo') and p.IsActive=true
                                ORDER BY p.Name];                

                
                idGruppo = ApexPages.currentPage().getParameters().get('idGruppo');
                nomeGruppo = ApexPages.currentPage().getParameters().get('nomeGruppo');
            }
            
            return Page.ArtMO_SelSott;
        }
        catch(Exception e){return SystemMessage.controllerError('SelezioneArticoliMO', e);}
        return null;
    }
    
    public PageReference findArticoli(){
        try{
            if(idSottogruppo != ApexPages.currentPage().getParameters().get('idSottogruppo')){
                extList = new ExtendedList(new List<List<Product2>>(),new List<Product2>());
                articoli = new List<Product2>();
                for(List<Product2> p:[SELECT p.Id, p.Name, Z_Selezionato__c, Z_MDN__c, Z_Sottogruppo__r.Z_MDN__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c, p.ProductCode
                                		FROM Product2 p
                                		WHERE Id IN (Select Product2Id From PricebookEntry Where (Pricebook2.Name like :Cost.LISTINO_GG+'%' and Pricebook2.IsActive=true) and IsActive=true and Product2.RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and Product2.Z_Sottogruppo__c=:ApexPages.currentPage().getParameters().get('idSottogruppo') and Product2.IsActive=true)
                                		ORDER BY p.ProductCode]){
                    extList.addAll(p);
                }

                indexArt = 0;
                articoli = (List<Product2>)extList.getList(indexArt);
                idSottogruppo = ApexPages.currentPage().getParameters().get('idSottogruppo');
                nomeSottogruppo = ApexPages.currentPage().getParameters().get('nomeSottogruppo');
            }
            
            return Page.ArtMO_SelArt;
        
        }
        catch(Exception e){return SystemMessage.controllerError('SelezioneArticoliMO', e);}
        return null;
    }
    
    public PageReference nextArticoli(){ indexArt++;articoli = (List<Product2>)extList.getList(indexArt);return null;}
    
    public PageReference prevArticoli(){indexArt--;articoli = (List<Product2>)extList.getList(indexArt); return null;}
    
    public Integer getMaxIndex(){
        return (extList.getSizeMainList()-1);
    }
    
    /*************************************
    * FINE Funzioni di ricerca prodotto
    **************************************/
    
    /*************************************
    * INIZIO Gestione metodi indirizzamento a pagina precedente
    **************************************/

    public PageReference previusMacrofamiglie()
    {
        return Page.ArtMO_SelMacr;
    }
    
    public PageReference previusFamiglie(){
        return Page.ArtMO_SelFam;
    }
    
    public PageReference previusGruppi(){
        return Page.ArtMO_SelGrup;
    }
    
    public PageReference previusSottogruppi(){
        return Page.ArtMO_SelSott;
    }
    
    /*************************************
    * FINE Gestione metodi indirizzamento a pagina precedente
    **************************************/
    
    /*************************************
    * INIZIO  Metodi di salvataggio righe MDN
    **************************************/
    
    public PageReference save(List<Product2> pricebook){
        try{
            if(pricebook!=null){
                List<Z_Articoli_MO__c> newArtMo = new List<Z_Articoli_MO__c>();
                
                for(Product2 curr: pricebook){if(curr.Z_Selezionato__c){newArtMo.add(new Z_Articoli_MO__c(Trattativa__c=trattativa.Id, Z_Prodotto__c=curr.Id));}}

                if(newArtMo.isEmpty()){
                    ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'Nessun prodotto è stato selezionato.');
                    ApexPages.addMessage(m); 
                }
                else{
                	
                	//30/10/2012:ABorsani: gestione sincrona ws sconti
                	WS_ScontiManager.retrieveScontiArticoliMO(newArtMo);
                	VariabiliStatiche.stopCalloutWsSconti = true;
                	
                    VariabiliStatiche.runSelezioneArticoliMO = true;
                    List<Database.SaveResult> result = Database.insert(newArtMo,false);
                    PageReference page = new PageReference('/'+idTrattativa);
                    
                    for(Database.SaveResult sr:result){
                        if(!sr.isSuccess()){ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR, sr.getErrors().get(0).getMessage()); ApexPages.addMessage(m); page = null;}
                    }
                    return page;
                }
            }
            else{
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'Nessun prodotto è stato selezionato.'); ApexPages.addMessage(m);
            }
            
        }
        catch(Exception e){
        	if(e instanceOf CalloutException){SystemMessage.messageError(Cost.msgErrorWsSconti);}
        	else{return SystemMessage.controllerError('SelezioneArticoliMO', e);}
            	
        }
        
        return null;
    }
    
    public PageReference saveOther(List<Product2> pricebook){
        try{
            if(pricebook!=null){
                List<Z_Articoli_MO__c> newArtMo = new List<Z_Articoli_MO__c>();
                for(Product2 curr: pricebook){ if(curr.Z_Selezionato__c){newArtMo.add(new Z_Articoli_MO__c(Trattativa__c=trattativa.Id, Z_Prodotto__c=curr.Id));}}

                if(newArtMo.isEmpty()){
                    ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'Nessun prodotto è stato selezionato.');
                    ApexPages.addMessage(m);
                }
                else{
                	//30/10/2012:ABorsani: gestione sincrona ws sconti
                	WS_ScontiManager.retrieveScontiArticoliMO(newArtMo);
                	VariabiliStatiche.stopCalloutWsSconti = true;
                	
                    VariabiliStatiche.runSelezioneArticoliMO = true;
                    Database.SaveResult[] result = Database.Insert(newArtMo,false);
                    
                    for(Database.SaveResult sr:result){if(!sr.isSuccess()){ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR, sr.getErrors().get(0).getMessage());ApexPages.addMessage(m);}}
                }
            }
            else{
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'Nessun prodotto è stato selezionato.'); ApexPages.addMessage(m);
            }
            
        }
        catch(Exception e){
        	if(e instanceOf CalloutException){SystemMessage.messageError(Cost.msgErrorWsSconti);}
        	else{return SystemMessage.controllerError('SelezioneArticoliMO', e);}	
        }
        
        return null;   
    }
    
    public PageReference save5(){
        List<Product2> selectedArt = new List<Product2>();
        List<Product2> newArticle = new List<Product2>();
        for(Product2 curr: articoli){if(curr.Z_Selezionato__c){selectedArt.add(curr);}}
        for(List<Product2> p: [SELECT p.Z_Selezionato__c, p.Z_Sconto_listino_GG__c, p.Z_MDN__c, p.Z_Sottogruppo__c, p.RecordTypeId, p.Z_Quantit_confezione__c, p.ProductCode, p.Name, p.Z_Macrofamiglia__c, p.IsActive, p.Id, p.Z_Gruppo__c, p.Z_Squadra__c, p.Description, p.Z_Costo_Produzione__c, p.RecordType.Name, Z_Sottogruppo__r.Z_MDN__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c, 
                                (SELECT Id, Pricebook2.Name, Pricebook2Id, Product2Id, UnitPrice, IsActive FROM PricebookEntries WHERE (Pricebook2.Name like :Cost.LISTINO_RR+'%' OR Pricebook2.Name like :Cost.LISTINO_GG+'%') AND IsActive=true) 
                                FROM Product2 p WHERE Id IN :selectedArt]){
            newArticle.addAll(p);
            for(Product2 curr: p){curr.Z_Selezionato__c=true;}
                
        }
        return save(newArticle);
    }
    
    public PageReference saveOther5(){
        List<Product2> selectedArt = new List<Product2>();
        List<Product2> newArticle = new List<Product2>();
        for(Product2 curr: articoli){ if(curr.Z_Selezionato__c){selectedArt.add(curr);}}
        for(List<Product2> p: [SELECT p.Z_Selezionato__c, p.Z_Sconto_listino_GG__c, p.Z_MDN__c, p.Z_Sottogruppo__c, p.RecordTypeId, p.Z_Quantit_confezione__c, p.ProductCode, p.Name, p.Z_Macrofamiglia__c, p.IsActive, p.Id, p.Z_Gruppo__c, p.Z_Squadra__c, 
                                p.Description, p.Z_Costo_Produzione__c, p.RecordType.Name, Z_Sottogruppo__r.Z_MDN__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c, 
                                (SELECT Id, Pricebook2.Name, Pricebook2Id, Product2Id, UnitPrice, IsActive FROM PricebookEntries WHERE (Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%') AND IsActive=true) 
                                FROM Product2 p WHERE Id IN :selectedArt]){
            newArticle.addAll(p);
            for(Product2 curr: p){ curr.Z_Selezionato__c=true;}
        }
        return saveOther(newArticle);
    }
    
    /*************************************
    * FINE Metodi di salvataggio righe MDN
    **************************************/
    
    public PageReference cancel(){
        PageReference page = new PageReference('/'+idTrattativa);
        page.setRedirect(true);
        return page;
    }
}