/**
* Emanuele Martini
* Data: 2 Marzo 2009
**/

public class ConsoleMDN_Profili 
{
    public Map<Id, Profile>                         profili{get; set;}
    public List<Z_Abilitazione_Profili_MDN__c>      profiliMDN{get; set;}

    private List<SelectOption>  mdnOptions{get; set;}
    
    public ConsoleMDN_Profili()
    {
        try
        {
            profiliMDN = [Select Id, Z_id_profilo__c, Z_Nome_profilo__c, Z_MDN__c From Z_Abilitazione_Profili_MDN__c order by Z_Nome_profilo__c];
            profili = new Map<Id, Profile>([Select Id, Name From Profile]);
            
            if(profiliMDN!=null)
            {
                renameProfile();
            }else
            {
                profiliMDN = new List<Z_Abilitazione_Profili_MDN__c>();
            }
            
            loadNewProfili();
        }catch(Exception e)
        {
            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR, 'Si è verificato un errore. Se il problema persiste contattare l\'amministratore di sistema comunicandogli l\'errore seguente:'+e);
            ApexPages.addMessage(m);
        }
    }
    
    /*************************************
    * INIZIO  Gestione profili
    **************************************/
    /*
    * Verifica se dei profili sono stati eliminati.In tal caso elimina il record corrispondente nella tabella
    * Abilitazione_Profili_MDN__c.
    */
    private void deleteOldProfile()
    {
        List<Z_Abilitazione_Profili_MDN__c> deletingProfile = new List<Z_Abilitazione_Profili_MDN__c>();
        
        for(Integer i=0; i<profiliMDN.size(); i++)
        {
            if(!(profili.containsKey(profiliMDN.get(i).Z_id_profilo__c)))   
            {
                deletingProfile.add(new Z_Abilitazione_Profili_MDN__c(Id = profiliMDN.get(i).Id));
                profiliMDN.remove(i);
                i--;
            }
        }
          
        delete(deletingProfile);
    }
    
    /*
    * Verifica se sono stati creati nuovi profili. In tal caso aggiunge alla lista dei record Abilitazione_Profili_MDN__c
    * i nuovi profili. Al salvataggio verranno creati i record fisici corrispondenti.
    */
    private void loadNewProfili()
    {
        Set<Id> temp = new Set<Id>();
        
        for(Z_Abilitazione_Profili_MDN__c x: profiliMDN)
            temp.add(x.Z_id_profilo__c);
        
        for(Profile p: profili.values())
        {
            if(!(temp.contains(p.Id)))
            {
                Z_Abilitazione_Profili_MDN__c curr = new Z_Abilitazione_Profili_MDN__c();
                curr.Z_Id_profilo__c = p.Id;
                curr.Z_Nome_profilo__c = p.Name;
                profiliMDN.add(curr);
            }
        }
    }
    
    /*
    * Verifica se dei profili esistenti sono stati rinominati. In tal caso modifica il nome del profilo nel record
    * corrispondente della tabella Abilitazione_Profili_MDN__c.
    */
    private void renameProfile()
    {
        for(Z_Abilitazione_Profili_MDN__c x: profiliMDN)
        {
            if(!x.Z_Nome_profilo__c.equals(profili.get(x.Z_Id_profilo__c).Name))
                x.Z_Nome_profilo__c = profili.get(x.Z_Id_profilo__c).Name;
        }
    }
    
    
    public List<Z_MDN__c> getMDN()
    {
        return Cost.get().MDN;
    }
    /*************************************
    * FINE  Gestione profili
    **************************************/
    
    /*************************************
    * INIZIO  Gestione bottoni pagina visualforce
    **************************************/
    public PageReference save()
    {
        try
        {
            deleteOldProfile();
            upsert(profiliMDN);
        }catch(Exception e)
        {
            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR, 'Si è verificato un errore durante il salvataggio. Se il problema persiste contattare l\'amministratore di sistema comunicandogli l\'errore seguente:'+e);
            ApexPages.addMessage(m);
        }
        
        PageReference page = new PageReference('/apex/consoleMDN');
        
        return page;
    }
    
    public PageReference cancel()
    {
        PageReference page = new PageReference('/apex/consoleMDN');
        page.setRedirect(true);

        return page;
    }
    /*************************************
    * FINE  Gestione bottoni pagina visualforce
    **************************************/
}