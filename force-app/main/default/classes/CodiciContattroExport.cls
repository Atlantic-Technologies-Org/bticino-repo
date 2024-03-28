/**
*   Author:         Rotatori Riccardo 
*   Company:        Atlantic Technologies S.P.A.
*   Creation Date:  17/02/2016
*   Description:    Estrarre i codici generati (per una richiesta puntuale) nell'entità "Richiesta Codici Contratto", in un file csv
*
**/
public with sharing class CodiciContattroExport {
    public Z_RichiestaCodiceContratto__c richiestaCodiciContr {get;set;}
    public transient List<Z_CodiciContratto__c>     richiestaContrattoList  {get;set;}
    public boolean  showLink            {get; set;}
    public String   attachName          {get; set;}
    public String   attachURL           {get; set;}
    public String   filename      		{get;set;}
    public String 	tipoVendita			{get;set;}
    
    public CodiciContattroExport(ApexPages.StandardController controller) 
    {
        String timestamp    =   String.valueOf(Datetime.now());
        try
        {
            richiestaCodiciContr    = (Z_RichiestaCodiceContratto__c)controller.getRecord();
            richiestaCodiciContr    = [SELECT Name,Z_Prodotto__r.ProductCode,Z_TipoVendita__c
                    					FROM Z_RichiestaCodiceContratto__c
                          				WHERE Id= :richiestaCodiciContr.Id];
            
            tipoVendita	=	retrieveTipoVendita(richiestaCodiciContr.Z_TipoVendita__c);
                
            retrieveLines();
            filename     =   richiestaCodiciContr.Name+'_';
            
            filename = filename+timestamp+'.csv';
        }
        catch (Exception e)
        {
            SystemMessage.MessageError(e);
        }
    }
    
    String retrieveTipoVendita (String t)
    {
        //Estrazione valori tendina e traduzioni nella mappa
        Map<String,String> mapPick2 = new Map<String,String>();
         
        Schema.DescribeFieldResult F = Z_RichiestaCodiceContratto__c.Z_TipoVendita__c.getDescribe();
        for(Schema.PicklistEntry pe : F.getPicklistValues())
        	mapPick2.put(pe.getValue(),pe.getLabel());
        
        return mapPick2.get(t);
    }
    
    void retrieveLines()
    {
        String codiceId = richiestaCodiciContr.Id;
        richiestaContrattoList  = new List<Z_CodiciContratto__c>();
        richiestaContrattoList = Database.query('SELECT Z_Codice__c,Z_CodiceCodif__c,toLabel(Z_TipoContratto__c),toLabel(Z_TipoServizio__c),Z_Richiesta__c,Z_Richiesta__r.Z_MesiGaranzia__c,Z_Assegnato__c,Z_Data_Assegnazione__c FROM Z_CodiciContratto__c WHERE Z_Richiesta__c=:codiceId');
    }
}