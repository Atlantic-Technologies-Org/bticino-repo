/*********************
* Creato da: Ramona
* Data: 28/03/2017
*********************/

public class ClonaMM
{
    
    public Z_Segnalazioni_Mercato__c        MM_Orig;
    public Boolean     viewLink{get; set;}
    
    public ClonaMM(ApexPages.StandardController stdController)
    {
        //Recupero il Caso da clonare
        MM_Orig = [Select Z_UtenteCreatore__c, Z_MM_Urgente__c, Z_MM_Tel__c, Z_MM_Tel_UteFin__c, 
                        Z_MM_Tel_Prop__c, Z_MM_Soluz_Diretta__c, Z_MM_SM__c, Z_MM_RisoltoCliente__c, 
                        Z_MM_RagSoc__c, Z_MM_RagSoc_UteFin__c, Z_MM_QtaPezzi__c, Z_MM_Prov__c, Z_MM_ProvUteFin__c, 
                        Z_MM_ProvProp__c, Z_MM_Prop__c, Z_MM_PezziDif__c, Z_MM_Ordine__c, Z_MM_Num_Totale__c,
                        Z_MM_Note_Lotto__c, Z_MM_Microsegnalazione__c, Z_MM_MailUteCreatore__c, Z_MM_Macrofam__c, 
                        Z_MM_MDC_IdAgente__c, Z_MM_LottoProd__c, Z_MM_Localita__c, Z_MM_Localita_Prop__c, 
                        Z_MM_Loc_UteFin__c, Z_MM_Indirizzo__c, Z_MM_Indirizzo_UteFin__c, Z_MM_Indirizzo_Prop__c, 
                        Z_MM_InCarico__c, Z_MM_Email__c, Z_MM_Email_UteFin__c, Z_MM_Email_Prop__c, 
                        Z_MM_CreaTable__c, Z_MM_CodArticolo__c, Z_MM_Cap__c, Z_MM_Cap_UteFin__c, Z_MM_Cap_Prop__c, 
                        Z_MM_AssSM__c, Z_Led_Stato__c, Name, Id, Z_SM_Stato__c, Z_SM_TipoSegn__c, Z_SM_DescrProb__c,
                        RecordTypeId, Z_SM_Desc_Prodotto__c, Z_MM_DescrProbOrig__c, Z_MM_Orig__c
                    From Z_Segnalazioni_Mercato__c z
                    Where Z_Segnalazioni_Mercato__c.Id = :ApexPages.currentPage().getParameters().get('id')];
                
                //System.debug ('*********** Z_SM_Desc_Prodotto__c ' + MM_Orig.Z_SM_Desc_Prodotto__c)   ;

                    
        viewLink = false;
    }
    
    public PageReference clonazione()
    {  
        PageReference page = null;
        
        Database.error err1;
        Z_Segnalazioni_Mercato__c MM_Clone = new Z_Segnalazioni_Mercato__c();
        
        try 
        {    
            MM_Clone = MM_Orig.clone(false,false);
            
            //Aggiungo il riferimento al caso originale
            MM_clone.Z_MM_Orig__c = MM_Orig.Id;
           
           //Permetto la clonazione solo se lo stato è chiuso e il flag che indica che è una MM è a true
            if (MM_Orig.Z_SM_Stato__c == cost.SM_STATO_CHIUSO  && MM_Orig.Z_MM_Microsegnalazione__c == true )
            {        
             //system.debug('&&&& caso .OwnerId:   ' + caso.OwnerId);
    
                    MM_Clone.Z_SM_Stato__c              = cost.SM_STATO_BOZZA;
                    MM_Clone.RecordTypeId               = Util_Segnalazioni.recTypeMM.Id;
                    MM_Clone.Z_SM_DescrProb__c          = '';
                    MM_Clone.Z_MM_DescrProbOrig__c      = MM_Orig.Z_SM_DescrProb__c;

             //system.debug('&&&& caso .Status:   ' + MM_Clone.Status);
            
             Database.SaveResult result1 = Database.insert(MM_Clone,false);
             
             //page = new PageReference('/'+MM_Clone.Id+'/e?retURL=%2F'+MM_Clone.Id);
             page = new PageReference('/'+MM_Clone.Id+'/e?retURL='+MM_Clone.Id);
             page.setRedirect(true);
             
            } else
            {
             //errore
             ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'ATTENZIONE!!! Operazione non valida. La segnalazione deve essere in stato chiuso."');
             ApexPages.addMessage(m);
             return null;
            }
            
        }catch(System.DMLException e)
        {
            if(MM_Clone!=null && MM_Clone.Id!=null)
              delete(MM_Clone);
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, SystemMessage.getWellFormedMessage(e)));
        }
        viewLink = true;
        return page;
    }
    
    public PageReference backSegn()
    {
        PageReference page = new PageReference('/'+MM_Orig.Id);
        system.debug('&&&& caso .page :   ' );
        //PageReference page = new PageReference('/500S0000001S1UW');
        system.debug('&&&& caso .page :   ' + page );
        
        page.setRedirect(true);
        return page;
    }
}