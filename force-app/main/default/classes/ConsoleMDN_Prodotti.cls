/**
* Eugenio Monticone
* Data: 5 Marzo 2009
**/

public class ConsoleMDN_Prodotti 
{
    String                           idTrattativa;
    public Opportunity               trattativa{get; set;}
    public List<Product2>            macrofamiglie{get; set;}
    public List<Product2>            famiglie{get; set;}
    public List<Product2>            gruppi{get; set;}
    public List<Product2>            sottogruppi{get; set;}
    public List<Product2>            articoli{get; set;}
    
    public String                    nomeMacrofamiglia{get; set;}
    public String                    nomeFamiglia{get; set;}
    public String                    nomeGruppo{get; set;}
    public String                    nomeSottogruppo{get; set;}
    
    public String                    idMacrofamiglia{get; set;}
    public String                    idFamiglia{get; set;}
    public String                    idGruppo{get; set;}
    public String                    idSottogruppo{get; set;}
    
    public Boolean                   Activ{get; set;}
    
    public ConsoleMDN_Prodotti()
    {
        
    }
    
    public List<Z_MDN__c> getMDN()
    {
        return Cost.get().MDN;
    }
    
    public List<Product2> getMacroFam()
    {
        if(macrofamiglie==null || Activ==True)
            macrofamiglie = [Select Id, Name, Z_MDN__c
                            From Product2
                            Where IsActive=true and RecordTypeId=:Cost.RECORD_TYPE_MACROFAMIGLIA];                              
        Activ=False;
        return macrofamiglie;
    }
    
    public PageReference findFamiglie()
    {
        if(idMacrofamiglia != ApexPages.currentPage().getParameters().get('idMacrofamiglia') || Activ==True)
        {
            famiglie = [Select RecordTypeId, Name, Id, Z_MDN__c 
                             From Product2 
                             Where IsActive=true and RecordTypeId=:Cost.RECORD_TYPE_SQUADRA and Z_Macrofamiglia__c=:ApexPages.currentPage().getParameters().get('idMacrofamiglia')];        
            
            idMacrofamiglia = ApexPages.currentPage().getParameters().get('idMacrofamiglia');
            nomeMacrofamiglia = ApexPages.currentPage().getParameters().get('nomeMacrofamiglia');
        }
        Activ=False;
        return Page.consoleMDN_Prodotti2;
    }
    
    public PageReference findGruppi()
    {
        if(idFamiglia != ApexPages.currentPage().getParameters().get('idFamiglia') || Activ==True)
        {
            gruppi = [Select RecordTypeId, Name, Id, Z_MDN__c 
                             From Product2 
                             Where IsActive=true and RecordTypeId=:Cost.RECORD_TYPE_GRUPPO and Z_Squadra__c=:ApexPages.currentPage().getParameters().get('idFamiglia')];
            
            idFamiglia = ApexPages.currentPage().getParameters().get('idFamiglia');
            nomeFamiglia = ApexPages.currentPage().getParameters().get('nomeFamiglia');
        }
        Activ=False;
        return Page.consoleMDN_Prodotti3;
    }
    
    public PageReference findSottogruppi()
    {
        if(idGruppo != ApexPages.currentPage().getParameters().get('idGruppo') || Activ==True)
        {
            sottogruppi = [Select RecordTypeId, Name, Id, Z_MDN__c
                                 From Product2 
                                 Where IsActive=true and RecordTypeId=:Cost.RECORD_TYPE_SOTTOGRUPPO and Z_Gruppo__c=:ApexPages.currentPage().getParameters().get('idGruppo')];
            
            idGruppo = ApexPages.currentPage().getParameters().get('idGruppo');
            nomeGruppo = ApexPages.currentPage().getParameters().get('nomeGruppo');
        }
        Activ=False;
        return Page.consoleMDN_Prodotti4;
    }
    
    public PageReference findArticoli()
    {
        if(idSottogruppo != ApexPages.currentPage().getParameters().get('idSottogruppo') || Activ==True)
        {
            articoli = [Select RecordTypeId, Name, Id, Z_MDN__c
                             From Product2 
                             Where IsActive=true and RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and Z_Sottogruppo__c=:ApexPages.currentPage().getParameters().get('idSottogruppo') and (Id IN (Select Product2Id From PricebookEntry Where ((Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%') and Pricebook2.IsActive=true) and IsActive=true))];
            
            idSottogruppo = ApexPages.currentPage().getParameters().get('idSottogruppo');
            nomeSottogruppo = ApexPages.currentPage().getParameters().get('nomeSottogruppo');
        }
        Activ=False;
        return Page.consoleMDN_Prodotti5;
    }
    
    public PageReference previusMacrofamiglie()
    {
        return Page.consoleMDN_Prodotti1;
    }
    
    public PageReference previusFamiglie()
    {
        return Page.consoleMDN_Prodotti2;
    }
    
    public PageReference previusGruppi()
    {
        return Page.consoleMDN_Prodotti3;
    }
    
    public PageReference previusSottogruppi()
    {
        return Page.consoleMDN_Prodotti4;
    }
    
    
    public PageReference cancel()
    {
        PageReference page = new PageReference('/apex/consoleMDN');
        page.setRedirect(true);
        return page;
    }
    
    public PageReference save1()
    {
        upsert(macrofamiglie);
        Activ=True;
        PageReference page = new PageReference('/apex/consoleMDN_Prodotti1');
        page.setRedirect(true);     
        return page;
    }
      
     public PageReference save2()
    {
        upsert(famiglie);
        Activ=True;
        PageReference page = new PageReference('/apex/consoleMDN_Prodotti2');
        return page;
    }
    
     public PageReference save3()
    {
        upsert(gruppi);
        Activ=True;
        PageReference page = new PageReference('/apex/consoleMDN_Prodotti3');
        return page;
    }
    
     public PageReference save4()
    {
        upsert(sottogruppi);
        Activ=True;
        PageReference page = new PageReference('/apex/consoleMDN_Prodotti4');
        return page;
    }
    
     public PageReference save5()
    {
        upsert(articoli);
        Activ=True;
        PageReference page = new PageReference('/apex/consoleMDN_Prodotti5');
        return page;
    }
}