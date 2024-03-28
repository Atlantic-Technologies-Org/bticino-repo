// Selezione Prodotto/Servizio in inserimento Impianto
public class SelezionePrdServizio {
    
    String                  idContratto;
    String                  contrCode;
    public String           idPrdServ{get; set;}  
    public String           nomePrdServ{get; set;}
    public List<Product2>   prdServ{get; set;}

    public SelezionePrdServizio () {

        //idContratto = ApexPages.currentPage().getParameters().get('idContratto');
        contrCode = ApexPages.currentPage().getParameters().get('contrCode');
        
        // Recupero i Prodotti/Servizi
        getPrdServ();

    }

    public List<Product2> getPrdServ() {        
        try        
        {    
            if(prdServ==null) {
                Product2 sq = [Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_SQUADRA and Name = 'SERVIZI'];
                prdServ = [Select p.Z_Selezionato__c, 
                                  p.ProductCode, 
                                  p.Name, 
                                  p.Z_Macrofamiglia__c,
                                  p.Z_Macrofamiglia__r.Name ,
                                  p.IsActive, 
                                  p.Z_Squadra__c,
                                  p.Z_Squadra__r.Name, 
                                  p.Description, 
                                  p.RecordType.Name,
                                  p.Z_Gruppo__c,
                                  p.Z_Gruppo__r.Name,
                                  p.Z_Sottogruppo__c,
                                  p.Z_Sottogruppo__r.Name                                  
                             From Product2 p                                 
                            Where p.Z_Squadra__c=:sq.Id and RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and p.IsActive=true and p.ProductCode like 'LG-%'
                            Order by p.Z_Sottogruppo__r.Name, p.Name];
            }
            return prdServ;
        }catch(Exception e)
        {
            SystemMessage.controllerError('SelezionePrdServizio', e);
            return null;
        }
    }

    /*
    public PageReference findPrdSrv() {
        try        
        {   
            if(idPrdServ != ApexPages.currentPage().getParameters().get('idPrdServ'))
            {
                Product2 sq = [Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_SQUADRA and Name = 'SERVIZI'];
                prdServ   = [Select p.Z_Selezionato__c, p.ProductCode, p.Name, p.Z_Macrofamiglia__c, p.Z_Macrofamiglia__r.Name, p.IsActive, p.Id, p.Z_Squadra__c, p.Z_Squadra__r.Name, p.RecordType.Name                            
                            From Product2 p                            
                            Where p.Z_Squadra__c=:sq.Id and p.IsActive=true and p.ProductCode like 'LG-%'                   
                            Order by p.Name];   
                            
                idPrdServ = ApexPages.currentPage().getParameters().get('idPrdServ');   
                nomePrdServ = ApexPages.currentPage().getParameters().get('nomePrdServ');         
            }       
        }catch(Exception e)
        {
            return SystemMessage.controllerError('findPrdSrv', e);
        }
        return null; 
    }
    
    public PageReference save() {            
        //return saveSquadra(customRis);
        return null;    
    }    
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idContratto);        
        page.setRedirect(true);      
        return page;          
    }
    */
}