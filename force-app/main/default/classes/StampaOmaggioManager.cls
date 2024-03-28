public class StampaOmaggioManager 
{
    //public List<Account>                          clienti {get; set;}
    
    public Account                                cliente {get; set;}
    public Z_Codici_Master_Trattative__c          infoTrat {get; set;}
    public Z_Codice_Master__c                     codiceOmaggio {get; set;}
    public List<Z_Articoli_MO__c>                 articoliOmaggio {get; set;}
    
    public StampaOmaggioManager()
    {
        String idCodiceOmaggio = ApexPages.currentPage().getParameters().get('idCodiceOmaggio');
        
        if(idCodiceOmaggio!=null)
        {
            codiceOmaggio = [Select Id, Name, Z_Sede_Invio_MO__c, Z_Sede_Invio_MO__r.Name, Z_Sede_Invio_MO__r.BillingStreet, Z_Sede_Invio_MO__r.BillingState, Z_Sede_Invio_MO__r.BillingPostalCode, Z_Sede_Invio_MO__r.BillingCountry, Z_Sede_Invio_MO__r.BillingCity, Z_Importo_MO_impegnato__c, Z_Articoli_MO__c,
                             (Select Name, Z_Prodotto__c, Z_Quantita_Omaggio__c, Z_MO_impegnato__c, Z_Trattativa__c From Articoli_in_MO__r),
                             (Select Z_Trattativa__r.AccountId, Z_Trattativa__r.OwnerId, Z_Trattativa__r.Z_IDtrattativa__c From Codici_master_trattative__r) 
                             From Z_Codice_Master__c
                             Where id=:idCodiceOmaggio];
            if(codiceOmaggio.Articoli_in_MO__r!=null)   
                articoliOmaggio = codiceOmaggio.Articoli_in_MO__r;
            
            if(codiceOmaggio.Codici_master_trattative__r!=null)
                infoTrat = codiceOmaggio.Codici_master_trattative__r.get(0);
                //cliente = [Select Name, BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity From Account Where id=:codiceOmaggio.Codici_master_trattative__r.get(0).Z_Trattativa__r.AccountId limit 1];
                
            /*if(codiceOmaggio.Codici_master_trattative__r!=null && codiceOmaggio.Codici_master_trattative__r.size>1)
            {
                List<Id> idClienti = new List<Id>();
                for(Z_Codici_Master_Trattative__c curr: codiceOmaggio.Codici_master_trattative__r)
                    idClienti.add(curr.Z_Trattativa__r.AccountId);
                clienti = [Select Name, BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity From Account Where id IN : idClienti];
            }*/    
        }
    }
    
    /*public PageReference deliverAsPDF() {
      PageReference pdf =  Page.stampaOmaggio;
        pdf.getParameters().put('p','p');
        pdf.setRedirect(true);
        return pdf;
      }

    public String chooseRender {
        get { return (ApexPages.currentPage().getParameters().get('p') != null) ? 'pdf' : null; }
    }*/
}