/**
* Emanuele Martini
* Data: 21 Dicembre 2009
**/

public class SelezioneArticoliMO2
{   
    private String idTrattativa;
    
    public Trattativa__c trattativa{get; set;}
    public List<Product2> prodottiTrovati{get; set;} 
    public String prodInfo{get; set;}
	public String coloreTrattativaScuro{get;set;}
	public String coloreiconaTrattativa{get;set;}
	public String iconaTrattativa{get;set;}
    
    public SelezioneArticoliMO2(){
        try{   
            idTrattativa = ApexPages.currentPage().getParameters().get('idTrattativa');
        	coloreTrattativaScuro = Cost.coloreTrattativaScuro;
        	coloreiconaTrattativa = Cost.coloreiconaTrattativa;
			iconaTrattativa = Cost.iconaTrattativa;
            if(trattativa==null){
                trattativa = [SELECT Id, Name,OwnerId,Cliente__c, Tipo_Trattativa__c,Canale__c,Famiglia_Articolo__c,GG_Punto_Vendita__c,Sede_Invio_MO_NC__c FROM Trattativa__c WHERE Id=:idTrattativa];//Pricebook2Id
            }

        }
        catch(Exception e){SystemMessage.controllerError('SelezioneArticoliMO2', e);}
    }

    public PageReference findProdotti(){
        try{
            if(prodInfo!=null && prodInfo!='' && prodInfo.length()>1){
                List<List<SObject>> searchList = [FIND :prodInfo IN ALL FIELDS RETURNING Product2 (productCode, name, id)];
                List<Product2> prodottiFind = (List<Product2>)searchList[0];

                List<Product2> currList = [
                        SELECT p.Z_Selezionato__c, p.Z_Sconto_listino_GG__c, p.Z_MDN__c, p.Z_Sottogruppo__c, p.RecordTypeId, p.Z_Quantit_Confezione__c, p.ProductCode, p.Name, p.Z_Macrofamiglia__c, p.IsActive, p.Id, p.Z_Gruppo__c, p.Z_Squadra__c, p.Description, p.Z_Costo_Produzione__c, p.RecordType.Name, Z_Sottogruppo__r.Z_Sconto_listino_GG__c,
                                
                            (SELECT Id, Pricebook2.Name, Pricebook2Id, Product2Id, UnitPrice, IsActive FROM PricebookEntries 
                            WHERE ((Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%') AND Pricebook2.IsActive=true) AND IsActive=true)
                                
                        FROM Product2 p
                        WHERE Id IN (
                                        SELECT Product2Id FROM PricebookEntry WHERE ((Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%') AND Pricebook2.IsActive=true) 
                                            AND IsActive=true  AND Product2.RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO AND Product2.IsActive=true 
                                            AND (Product2.Z_MDN__c includes (:trattativa.Tipo_Trattativa__c) OR Product2.Z_Sottogruppo__r.Z_MDN__c includes (:trattativa.Tipo_Trattativa__c)) AND Product2.Id IN :prodottiFind
                                    )
                        ORDER BY p.Name LIMIT 900
                                ];


                prodottiTrovati = new List<Product2>();
                //for()
                prodottiTrovati.addAll(currList);

            }
            else{ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'Il campo di ricerca deve contenere più di un carattere.');ApexPages.addMessage(m);}
        }
        catch(Exception e){return SystemMessage.controllerError('SelezioneArticoliMO2', e);}

        return null;
    }
    
    public PageReference save(){
        try{
            if(prodottiTrovati!=null){
                List<Z_Articoli_MO__c> newArtMO = new List<Z_Articoli_MO__c>();
                
                for(Product2 curr: prodottiTrovati){
                    if(curr.Z_Selezionato__c){
                        newArtMo.add(new Z_Articoli_MO__c(Trattativa__c=trattativa.Id, Z_Prodotto__c=curr.Id));
                    }
                }


                if(newArtMO.isEmpty()){
                    ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'Nessun prodotto è stato selezionato.');
                    ApexPages.addMessage(m);  
                }
                else{
                	
                	//30/10/2012:ABorsani: gestione sincrona ws sconti
                	WS_ScontiManager.retrieveScontiArticoliMO(newArtMo);
                	VariabiliStatiche.stopCalloutWsSconti = true;               	
                    VariabiliStatiche.runSelezioneArticoliMO = true;
                    Database.SaveResult[] result = Database.Insert(newArtMO,false);
                    PageReference page = new PageReference('/'+idTrattativa);                   
                    for(Database.SaveResult sr:result){
                        if(!sr.isSuccess()){ ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR, sr.getErrors().get(0).getMessage());ApexPages.addMessage(m);page = null;}
                    }
                    return page;
                }
            }
            else{           	
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'Nessun prodotto è stato selezionato.');
                ApexPages.addMessage(m);
            }
        }
        catch(Exception e){
            if(e instanceOf CalloutException){SystemMessage.messageError(Cost.msgErrorWsSconti);}		
            else{return SystemMessage.controllerError('SelezioneArticoliMO2', e);} 	
        }  
        
        return null; 
    }
    
    public PageReference saveOther(){
        try{
            if(prodottiTrovati!=null){
            	
                List<Z_Articoli_MO__c> newArtMO = new List<Z_Articoli_MO__c>();
                
                for(Product2 curr: prodottiTrovati){
                    if(curr.Z_Selezionato__c)
                        newArtMo.add(new Z_Articoli_MO__c(Trattativa__c=trattativa.Id, Z_Prodotto__c=curr.Id));
                }
                if(newArtMO.isEmpty()){
                    ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'Nessun prodotto è stato selezionato.');
                    ApexPages.addMessage(m);
                }
                else{
                	//30/10/2012:ABorsani: gestione sincrona ws sconti
                	WS_ScontiManager.retrieveScontiArticoliMO(newArtMo);
                	VariabiliStatiche.stopCalloutWsSconti = true;                	
                    VariabiliStatiche.runSelezioneArticoliMO = true;
                    Database.SaveResult[] result = Database.Insert(newArtMO,false);                   
                    for(Database.SaveResult sr:result){
                        if(!sr.isSuccess()){ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR, sr.getErrors().get(0).getMessage());ApexPages.addMessage(m);}
                    }
                }
            }
            else{
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'Nessun prodotto è stato selezionato.');
                ApexPages.addMessage(m);
            }
            
        }
        catch(Exception e){
        	if(e instanceOf CalloutException){SystemMessage.messageError(Cost.msgErrorWsSconti);}
        	else{return SystemMessage.controllerError('SelezioneArticoliMO2', e);} 	
        }
        return null;   
    }
    
    public PageReference cancel(){
        PageReference page = new PageReference('/'+idTrattativa);
        page.setRedirect(true);
        return page;
    }
}