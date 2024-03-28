/**
* Emanuele Martini
* Data: 4 Marzo 2009
**/

public class SelezioneProdotti
{
    String                           idTrattativa;
    //public Opportunity               trattativa{get; set;}
    public Trattativa__c               trattativa{get; set;}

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

    public ExtendedList              extList{get;set;}
    public Integer                   indexArt{get;set;}

    public SelezioneProdotti(){

        try
        {
            idTrattativa = ApexPages.currentPage().getParameters().get('idTrattativa');
            //system.debug('$$$ idTrattativa' +idTrattativa);
            if(trattativa==null)
                /* Roberto per sostituzione oggetto opportunity in trattativa__c
                trattativa = [Select Id, Name, Z_Tipo_Negoziazione__c, Z_Canale__c, Pricebook2Id, Z_Famiglia_Articolo__c, Z_GGRiferimento__c,
                					 Z_Sede_Invio_Materiale_Omaggio__c,AccountId, OwnerId
                              From Opportunity
                              Where Id=:idTrattativa];*/
                trattativa = [Select Id, Name,
                                     Tipo_Trattativa__c,//Z_Tipo_Negoziazione__c,
                                      Canale__c, //Z_Canale__c
                                      //Pricebook2Id, non c'è più
                                      Famiglia_Articolo__c, //Z_Famiglia_Articolo__c,
                                      GG_Punto_Vendita__c, // Z_GGRiferimento__c,
                              	      Sede_Invio_MO_NC__c, //Z_Sede_Invio_Materiale_Omaggio__c,
                                      Cliente__c, //AccountId,
                                      OwnerId
                                  From Trattativa__c
                               Where Id=:idTrattativa];
           //system.debug('$$$ trattativa' +trattativa);
        }catch(Exception e)
        {
            SystemMessage.controllerError('selezioneProdotti', e);
        }
    }

    /*************************************
    * INIZIO Funzioni di ricerca prodotto
    **************************************/

    public List<Product2> getMacroFam()
    {
        try
        {
            if(macrofamiglie==null)

            	//05/06/2013:ABorsani: aggiunto campo costo PDB
            	//18/04/2017:ABorsani:aggiunto campo Z_QtaMinAcq__c per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
                macrofamiglie = [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c, ProductCode,
                						Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_Produzione__c, RecordType.Name,
                						Z_CostoPDB__c, Z_QtaMinAcq__c
                                 From Product2
                                 Where RecordTypeId=:Cost.RECORD_TYPE_MACROFAMIGLIA and IsActive=true
                                 Order by Name];

            return macrofamiglie;
        }catch(Exception e)
        {
            SystemMessage.controllerError('selezioneProdotti', e);
            return null;
        }

    }

    public PageReference findFamiglie()
    {
        try
        {
            if(idMacrofamiglia != ApexPages.currentPage().getParameters().get('idMacrofamiglia'))
            {
            	//05/06/2013:ABorsani: aggiunto campo costo PDB
            	//18/04/2017:ABorsani:aggiunto campo Z_QtaMinAcq__c per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
                famiglie = [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c, ProductCode,
                					Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_Produzione__c, RecordType.Name,
                					Z_CostoPDB__c, Z_QtaMinAcq__c
                            From Product2
                            Where RecordTypeId=:Cost.RECORD_TYPE_SQUADRA and
                            		Z_Macrofamiglia__c=:ApexPages.currentPage().getParameters().get('idMacrofamiglia') and
                            		IsActive=true
                            Order by Name];

                idMacrofamiglia = ApexPages.currentPage().getParameters().get('idMacrofamiglia');
                nomeMacrofamiglia = ApexPages.currentPage().getParameters().get('nomeMacrofamiglia');
            }

            return Page.selezioneFamiglie;
        }catch(Exception e)
        {
            return SystemMessage.controllerError('selezioneProdotti', e);
        }

    }

    public PageReference findGruppi()
    {
        try
        {
            if(idFamiglia != ApexPages.currentPage().getParameters().get('idFamiglia'))
            {
            	//05/06/2013:ABorsani: aggiunto campo costo PDB
            	//18/04/2017:ABorsani:aggiunto campo Z_QtaMinAcq__c per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
                gruppi = [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c, ProductCode,
                				Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_Produzione__c, RecordType.Name,
                				Z_CostoPDB__c, Z_QtaMinAcq__c
                            From Product2
                            Where RecordTypeId=:Cost.RECORD_TYPE_GRUPPO and
                            		Z_Squadra__c=:ApexPages.currentPage().getParameters().get('idFamiglia') and
                            		IsActive=true
                            Order by Name];

                idFamiglia = ApexPages.currentPage().getParameters().get('idFamiglia');
                nomeFamiglia = ApexPages.currentPage().getParameters().get('nomeFamiglia');
            }

            return Page.selezioneGruppi;
        }catch(Exception e)
        {
            return SystemMessage.controllerError('selezioneProdotti', e);
        }

    }

    public PageReference findSottogruppi()
    {
        try
        {
            if(idGruppo != ApexPages.currentPage().getParameters().get('idGruppo'))
            {
            	//05/06/2013:ABorsani: aggiunto campo costo PDB
            	//18/04/2017:ABorsani:aggiunto campo Z_QtaMinAcq__c per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
                sottogruppi = [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c, ProductCode,
                						Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_Produzione__c, RecordType.Name,
                						Z_CostoPDB__c, Z_QtaMinAcq__c
                                From Product2
                                Where RecordTypeId=:Cost.RECORD_TYPE_SOTTOGRUPPO and
                                		Z_Gruppo__c=:ApexPages.currentPage().getParameters().get('idGruppo') and
                                		IsActive=true
                                Order by Name];


                idGruppo = ApexPages.currentPage().getParameters().get('idGruppo');
                nomeGruppo = ApexPages.currentPage().getParameters().get('nomeGruppo');
            }

            return Page.selezioneSottogruppi;
        }catch(Exception e)
        {
            return SystemMessage.controllerError('selezioneProdotti', e);
        }

    }

    public PageReference findArticoli()
    {
        try
        {
            if(idSottogruppo != ApexPages.currentPage().getParameters().get('idSottogruppo'))
            {
                extList = new ExtendedList(new List<List<Product2>>(),new List<Product2>());
                articoli = new List<Product2>();

                //29/01/2015:ABorsani: aggiunta replicata distinzione trattative 09
                //if(trattativa.Z_Tipo_Negoziazione__c!=Cost.NEGOZIAZIONE_09)
                if(trattativa.Tipo_Trattativa__c!=Cost.NEGOZIAZIONE_09)
	                for(List<Product2> p:[Select Id, Name, Z_Selezionato__c, Z_MDN__c, Z_Sottogruppo__r.Z_MDN__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c, ProductCode
	                                		From Product2
	                                		/*
	                                		//29/01/2015:ABorsani: allineamento logica come da pulsante "Ricerca Prodotto"
	                                		Where Id IN (Select Product2Id
	                                					 From PricebookEntry
	                                					 Where (Pricebook2.Name like :Cost.LISTINO_GG+'%' and Pricebook2.IsActive=true)
	                                					 		and IsActive=true
	                                					 		and Product2.RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO
	                                					 		and Product2.Z_Sottogruppo__c=:ApexPages.currentPage().getParameters().get('idSottogruppo')
	                                					 		and Product2.IsActive=true)
	                                		*/
	                                				//Seleziono i prodotti dalle righe listino
	                                     			//1) Associate ai listini RR o GG e che siano attivi
	                                     			//2) La riga listino deve essere attiva
	                                     			//3) Il prodotto deve essere un articolo e attivo
	                                     			//4) Il prodotto deve essere incluso per il tipo di trattativa attuale oppure il sottogruppo include il tipo di trattativa attuale
	                                     			Where Id IN (Select Product2Id
	                                     						 From PricebookEntry
	                                     						 Where ((Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%')
	                                     						         and Pricebook2.IsActive=true)
	                                     						         and IsActive=true
	                                     						         and Product2.RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO
	                                     						         and Product2.IsActive=true
	                                     						         and Product2.Z_Sottogruppo__c=:ApexPages.currentPage().getParameters().get('idSottogruppo')
	                                     						         and
	                                     						         // (Product2.Z_MDN__c includes (:trattativa.Z_Tipo_Negoziazione__c) or
                                                           // Product2.Z_Sottogruppo__r.Z_MDN__c includes (:trattativa.Z_Tipo_Negoziazione__c))
                                                           (Product2.Z_MDN__c includes (:trattativa.Tipo_Trattativa__c) or
	                                     						          Product2.Z_Sottogruppo__r.Z_MDN__c includes (:trattativa.Tipo_Trattativa__c))
	                                     						         )

	                                		Order by ProductCode])
	                    extList.addAll(p);

	            else
	            	for(List<Product2> p:[Select Id, Name, Z_Selezionato__c, Z_MDN__c, Z_Sottogruppo__r.Z_MDN__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c, ProductCode
	                                	  From Product2

	            							//Seleziono i prodotti dalle righe listino
	                                     	//1) Associate ai listini RR o GG e che siano attivi
	                                     	//2) La riga listino deve essere attiva
	                                     	//3) Il prodotto deve essere un articolo e attivo e con costo di produzione >0
	                                     	//4) Il prodotto deve essere incluso per il tipo di trattativa attuale oppure il sottogruppo include il tipo di trattativa attuale
	                                     	Where Id IN (Select Product2Id
	                                     				 From PricebookEntry
	                                     				 Where ((Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%')
	                                     				 		and Pricebook2.IsActive=true)
	                                     						and IsActive=true
	                                     						and Product2.RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO
	                                     						and Product2.IsActive=true
	                                     						and Product2.Z_Sottogruppo__c=:ApexPages.currentPage().getParameters().get('idSottogruppo')
	                                     						and Product2.Z_Costo_produzione__c>0
	                                     						and
	                                     						// (Product2.Z_MDN__c includes (:trattativa.Z_Tipo_Negoziazione__c) or
	                                     						//  Product2.Z_Sottogruppo__r.Z_MDN__c includes (:trattativa.Z_Tipo_Negoziazione__c))
                                                   (Product2.Z_MDN__c includes (:trattativa.Tipo_Trattativa__c) or
 	                                     						 Product2.Z_Sottogruppo__r.Z_MDN__c includes (:trattativa.Tipo_Trattativa__c))
	                                     						)
	                                      Order by ProductCode])
	           			extList.addAll(p);

                /*extList.addAll([Select Id, Name, Z_Selezionato__c, Z_MDN__c, Z_Sottogruppo__r.Z_MDN__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c
                        		From Product2
                        		Where Id IN (Select Product2Id
                        					From PricebookEntry
                        					Where (Pricebook2.Name like :Cost.LISTINO_GG+'%') and
                        							IsActive=true and
                        							Product2.RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and
                        							Product2.Z_Sottogruppo__c=:ApexPages.currentPage().getParameters().get('idSottogruppo') and
                        							Product2.IsActive=true)
                        		Order by p.ProductCode]);*/

                indexArt = 0;
                articoli = (List<Product2>)extList.getList(indexArt);

                idSottogruppo = ApexPages.currentPage().getParameters().get('idSottogruppo');
                nomeSottogruppo = ApexPages.currentPage().getParameters().get('nomeSottogruppo');
            }

            return Page.selezioneArticoli;

        }catch(Exception e)
        {
            return SystemMessage.controllerError('selezioneProdotti', e);
        }

    }

    public PageReference nextArticoli()
    {
        indexArt++;
        articoli = (List<Product2>)extList.getList(indexArt);
        return null;
    }

    public PageReference prevArticoli()
    {
        indexArt--;
        articoli = (List<Product2>)extList.getList(indexArt);
        return null;
    }

    public Integer getMaxIndex()
    {
        return (extList.getSizeMainList()-1);
    }

    /*public PageReference findArticoli()
    {
        try
        {
            if(idSottogruppo != ApexPages.currentPage().getParameters().get('idSottogruppo'))
            {

                articoli = new List<Product2>();
                for(List<Product2> p:[Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c, ProductCode,
                							Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_Produzione__c, RecordType.Name,
                							Z_Sottogruppo__r.Z_MDN__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c,
                                			(Select Id, Pricebook2.Name, Pricebook2Id, Product2Id, UnitPrice, IsActive
                                			From PricebookEntries
                                			Where (Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%') and
                                					IsActive=true)
                            			From Product2
                                		Where Id IN (Select Product2Id
                                						From PricebookEntry
                                						Where (Pricebook2.Name like :Cost.LISTINO_GG+'%') and
                                								IsActive=true and
                                								Product2.RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and
                                								Product2.Z_Sottogruppo__c=:ApexPages.currentPage().getParameters().get('idSottogruppo') and
                                								Product2.IsActive=true)
                                		Order by Name])
                {
                    articoli.addAll(p);
                }

                idSottogruppo = ApexPages.currentPage().getParameters().get('idSottogruppo');
                nomeSottogruppo = ApexPages.currentPage().getParameters().get('nomeSottogruppo');
            }

            return Page.selezioneArticoli;

        }catch(Exception e)
        {
            return SystemMessage.controllerError('selezioneProdotti', e);
        }
    }*/

    /*************************************
    * FINE Funzioni di ricerca prodotto
    **************************************/

    /*************************************
    * INIZIO Gestione metodi indirizzamento a pagina precedente
    **************************************/

    public PageReference previusMacrofamiglie()
    {
        return Page.selezioneMacrofamiglie;
    }

    public PageReference previusFamiglie()
    {
        return Page.selezioneFamiglie;
    }

    public PageReference previusGruppi()
    {
        return Page.selezioneGruppi;
    }

    public PageReference previusSottogruppi()
    {
        return Page.selezioneSottogruppi;
    }

    /*************************************
    * FINE Gestione metodi indirizzamento a pagina precedente
    **************************************/

    /*************************************
    * INIZIO  Metodi di salvataggio righe MDN
    **************************************/

    public PageReference save(List<Product2> pricebook)
    {
        system.debug('BOBH2O - IN Save');
        try
        {
          system.debug('BOBH2O - IN Save');
            if(pricebook!=null)
            {
              system.debug('BOBH2O - if(pricebook!=null)');
                List<Z_Righe_MDN__c> newRighe = new List<Z_Righe_MDN__c>();

                for(Product2 curr: pricebook)
                    if(curr.Z_Selezionato__c)
                        newRighe.add(RigheMDN_Manager.createRigaMDN(curr, trattativa));

                if(newRighe.isEmpty())
                {
                    SystemMessage.messageWarning('Nessun prodotto è stato selezionato.');
                    return null;
                }else{
                  system.debug('BOBH2O - articoli selezionati');
                	//29/10/2012:Aborsani: invocazione ws sconti
                	WS_ScontiManager.retrieveScontiMDN(newRighe, trattativa);
                  system.debug('BOBH2O - dopo WS_ScontiManager');
                	VariabiliStatiche.stopCalloutWsSconti = true;

                    List<Database.SaveResult> result = Database.insert(newRighe,false);
                    PageReference page = RigheMDN_Manager.getCurrectEditPage(trattativa);

                    for(Database.SaveResult sr:result)
                        if(!sr.isSuccess())
                        {
                            system.debug('ftexc ' + sr.getErrors());
                            SystemMessage.messageError(sr.getErrors().get(0).getMessage());
                            page = null;
                        }

                    return page;
                }
            }else
            {
                SystemMessage.messageWarning('Nessun prodotto è stato selezionato.');
                return null;
            }
        }catch(Exception e){

        	if(e instanceOf CalloutException){
                system.debug('ftexc ' + e);
            	SystemMessage.messageError(Cost.msgErrorWsSconti);
        		return null;

        	}else
            	return SystemMessage.controllerError('selezioneProdotti', e);
        }

    }

    public PageReference saveOther(List<Product2> pricebook)
    {
        try
        {
            if(pricebook!=null)
            {
                List<Z_Righe_MDN__c> newRighe = new List<Z_Righe_MDN__c>();

                for(Product2 curr: pricebook)
                    if(curr.Z_Selezionato__c)
                        newRighe.add(RigheMDN_Manager.createRigaMDN(curr, trattativa));

                if(newRighe.isEmpty()){

                    SystemMessage.messageWarning('Nessun prodotto è stato selezionato.');
                }else{

                	//29/10/2012:Aborsani: invocazione ws sconti
                	WS_ScontiManager.retrieveScontiMDN(newRighe, trattativa);
                	VariabiliStatiche.stopCalloutWsSconti = true;

                    Database.SaveResult[] result = Database.Insert(newRighe,false);

                    for(Database.SaveResult sr:result)
                        if(!sr.isSuccess()){
                                system.debug('ftexc ' + sr.getErrors());
                            SystemMessage.messageError(sr.getErrors().get(0).getMessage());
                        }
                }

            }else{

                SystemMessage.messageWarning('Nessun prodotto è stato selezionato.');
            }

        }catch(Exception e){

        	if(e instanceOf CalloutException){
                system.debug('ftexc ' + e);
            	SystemMessage.messageError(Cost.msgErrorWsSconti);
            }

        	else{
                return SystemMessage.controllerError('selezioneProdotti', e);
            }

        }

        return null;
    }

    public PageReference save1()
    {
        return save(macrofamiglie);
    }

    public PageReference save2()
    {
        return save(famiglie);
    }

    public PageReference save3()
    {
        return save(gruppi);
    }

    public PageReference save4()
    {
        return save(sottogruppi);
    }

    public PageReference save5()
    {
        List<Product2> selectedArt = new List<Product2>();
        List<Product2> newArticle = new List<Product2>();
        for(Product2 curr: articoli)
            if(curr.Z_Selezionato__c)
                selectedArt.add(curr);

        //05/06/2013:ABorsani: aggiunto campo costo PDB
        //18/04/2017:ABorsani:aggiunto campo Z_QtaMinAcq__c per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
        for(List<Product2> p: [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c, ProductCode,
										Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_Produzione__c, RecordType.Name,
										Z_Sottogruppo__r.Z_MDN__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c, Z_CostoPDB__c, Z_QtaMinAcq__c,
										(Select Id, Pricebook2.Name, Pricebook2Id, Product2Id, UnitPrice, IsActive
										 From PricebookEntries
										 Where ((Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%')
												and Pricebook2.IsActive=true
											   )and IsActive=true
										)
								From Product2
								Where Id IN :selectedArt]){

            newArticle.addAll(p);
            for(Product2 curr: p)
                curr.Z_Selezionato__c=true;
        }

        return save(newArticle);
    }

    public PageReference saveOther1()
    {
        return saveOther(macrofamiglie);
    }

    public PageReference saveOther2()
    {
        return saveOther(famiglie);
    }

    public PageReference saveOther3()
    {
        return saveOther(gruppi);
    }

    public PageReference saveOther4()
    {
        return saveOther(sottogruppi);
    }

    public PageReference saveOther5()
    {
        List<Product2> selectedArt = new List<Product2>();
        List<Product2> newArticle = new List<Product2>();
        for(Product2 curr: articoli)
            if(curr.Z_Selezionato__c)
                selectedArt.add(curr);

        //05/06/2013:ABorsani: aggiunto campo costo PDB
        //18/04/2017:ABorsani:aggiunto campo Z_QtaMinAcq__c per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
        for(List<Product2> p: [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c, ProductCode,
										Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_Produzione__c, RecordType.Name,
										Z_Sottogruppo__r.Z_MDN__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c, Z_CostoPDB__c, Z_QtaMinAcq__c,
										(Select Id, Pricebook2.Name, Pricebook2Id, Product2Id, UnitPrice, IsActive
										 From PricebookEntries
										 Where ((Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%')
												and Pricebook2.IsActive=true
											   )and IsActive=true
										)
								From Product2 p
								Where Id IN :selectedArt])
        {
            newArticle.addAll(p);
            for(Product2 curr: p)
                curr.Z_Selezionato__c=true;
        }

        return saveOther(newArticle);
    }

    /*************************************
    * FINE Metodi di salvataggio righe MDN
    **************************************/

    public PageReference cancel()
    {
        PageReference page = new PageReference('/'+idTrattativa);
        page.setRedirect(true);
        return page;
    }
}