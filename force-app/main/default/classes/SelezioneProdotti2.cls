/**
* Emanuele Martini
* Data: 4 Marzo 2009
**/

public class SelezioneProdotti2
{
    private String                  idTrattativa;

    //BICSWT294 public Opportunity              trattativa{get; set;}
    public Trattativa__c            trattativa{get; set;}
    public List<Product2>           prodottiTrovati{get; set;}
    public String                   prodInfo{get; set;}//searchForm{get; set;}

    public SelezioneProdotti2()
    {
        try
        {
            idTrattativa = ApexPages.currentPage().getParameters().get('idTrattativa');

            if(trattativa==null)
            	//19/12/2012:ABorsani: aggiunto campi Z_GGRiferimento__r.Z_IDCliente__c, Z_ID_Cliente__c
            	//03/08/2015:SAnastasi aggiunto campo Account.Z_IDCliente__c
              /* BICSWT294
              trattativa = [Select Id, Name, Z_Tipo_Negoziazione__c, Z_Canale__c, Pricebook2Id, Z_Famiglia_Articolo__c,
                					 Z_GGRiferimento__c, Z_Sede_Invio_Materiale_Omaggio__c, AccountId, OwnerId,
                					 Z_GGRiferimento__r.Z_IDCliente__c, Z_ID_Cliente__c, Account.Z_IDCliente__c
                              From Opportunity
                              Where Id=:idTrattativa];
              */

              trattativa = [Select Id, Name, Tipo_Trattativa__c,Canale__c,
                                   //BICSWT294 Pricebook2Id,
                                   Famiglia_Articolo__c,
                					         GG_Punto_Vendita__c, Sede_Invio_MO_NC__c, Cliente__c, OwnerId,
                					         GG_Punto_Vendita__r.Z_IDCliente__c,
                                   //BICSWT294 Z_ID_Cliente__c,
                                   Cliente__r.Z_IDCliente__c
                              From Trattativa__c
                              Where Id=:idTrattativa];
        }catch(Exception e)
        {
            SystemMessage.controllerError('selezioneProdotti2', e);
        }
    }

    public PageReference findProdotti()
    {
        try
        {
            if(prodInfo!=null && prodInfo!='' && prodInfo.length()>1)
            {
                List<List<SObject>> searchList = [FIND :prodInfo IN ALL FIELDS RETURNING Product2 (productCode, name, id)];
                List<Product2> prodottiFind = (List<Product2>)searchList[0];

                //BICSWT294 if(trattativa.Z_Famiglia_Articolo__c.equals(Cost.FAMIGLIA) || trattativa.Z_Famiglia_Articolo__c.equals(Cost.PREVENTIVO))
                if(trattativa.Famiglia_Articolo__c.equals(Cost.FAMIGLIA) || trattativa.Famiglia_Articolo__c.equals(Cost.PREVENTIVO))
                {
                    prodottiTrovati = [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_Confezione__c, ProductCode, Name,
                                              Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_Produzione__c, RecordType.Name
                                     From Product2
                                     //BICSWT294 Where RecordTypeId<>:Cost.RECORD_TYPE_ARTICOLO and IsActive=true and Z_MDN__c includes (:trattativa.Z_Tipo_Negoziazione__c) and Id IN :prodottiFind
                                     Where RecordTypeId<>:Cost.RECORD_TYPE_ARTICOLO and IsActive=true
                                       and Z_MDN__c includes (:trattativa.Tipo_Trattativa__c) and Id IN :prodottiFind
                                     Order by ProductCode limit 900];
                //}else if(trattativa.Z_Famiglia_Articolo__c.equals(Cost.ARTICOLO))
                }else if(trattativa.Famiglia_Articolo__c.equals(Cost.ARTICOLO))
                {

                    prodottiTrovati = new List<Product2>();

                    //20/01/2011:ABorsani: diversificazione interrogazioni per tipologia trattativa
                    //BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c != Cost.NEGOZIAZIONE_09)
                    if(trattativa.Tipo_Trattativa__c != Cost.NEGOZIAZIONE_09)
                    	//18/04/2017:ABorsani:aggiunto campo Z_QtaMinAcq__c per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
	                    for(List<Product2> currList: [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_Confezione__c, ProductCode,
	                    									Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_Produzione__c, RecordType.Name,
	                    									Z_Sottogruppo__r.Z_Sconto_listino_GG__c, Z_CostoPDB__c, Z_QtaMinAcq__c,
                            								(Select Id, Pricebook2.Name, Pricebook2Id, Product2Id, UnitPrice, IsActive
                            								 From PricebookEntries
                            								 Where ((Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%')
                            								        and Pricebook2.IsActive=true) and IsActive=true
                            								 )
	                                     			From Product2
	                                     			//Seleziono i prodotti dalle righe listino
	                                     			//1) Associate ai listini RR o GG e che siano attivi
	                                     			//2) La riga listino deve essere attiva
	                                     			//3) Il prodotto deve essere un articolo e attivo
	                                     			//4) Il prodotto deve essere incluso per il tipo di trattativa attuale oppure il sottogruppo include il tipo di trattativa attuale
	                                     			Where Id IN (Select Product2Id From PricebookEntry
	                                     						 Where ((Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%') and Pricebook2.IsActive=true)
	                                     						         and IsActive=true and Product2.RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and Product2.IsActive=true and
	                                     						         //BICSWT294 (Product2.Z_MDN__c includes (:trattativa.Z_Tipo_Negoziazione__c) or Product2.Z_Sottogruppo__r.Z_MDN__c includes (:trattativa.Z_Tipo_Negoziazione__c))
                                                           (Product2.Z_MDN__c includes (:trattativa.Tipo_Trattativa__c) or Product2.Z_Sottogruppo__r.Z_MDN__c includes (:trattativa.Tipo_Trattativa__c))
	                                     						         and Product2.Id IN :prodottiFind)
	                                     			Order by Name limit 900])
	                    {
	                        prodottiTrovati.addAll(currList);
	                    }
	               else
	               	//20/01/2011:ABorsani: aggiunta condizione per trattative diverse da 09
	               	//05/06/2013:ABorsani: aggiunto campo costo PDB
	               	//18/04/2017:ABorsani:aggiunto campo Z_QtaMinAcq__c per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
	               	for(List<Product2> currList: [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_Confezione__c, ProductCode,
	                    									Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_Produzione__c, RecordType.Name,
	                    									Z_Sottogruppo__r.Z_Sconto_listino_GG__c, Z_CostoPDB__c, Z_QtaMinAcq__c,
	                                    								(Select Id, Pricebook2.Name, Pricebook2Id, Product2Id, UnitPrice, IsActive
	                                    								 From PricebookEntries
	                                    								 Where ((Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%')
	                                    								        and Pricebook2.IsActive=true) and IsActive=true
	                                    								 )
	                                     			From Product2
	                                     			//Seleziono i prodotti dalle righe listino
	                                     			//1) Associate ai listini RR o GG e che siano attivi
	                                     			//2) La riga listino deve essere attiva
	                                     			//3) Il prodotto deve essere un articolo e attivo e con costo di produzione >0
	                                     			//4) Il prodotto deve essere incluso per il tipo di trattativa attuale oppure il sottogruppo include il tipo di trattativa attuale
	                                     			Where Id IN (Select Product2Id From PricebookEntry
	                                     						 Where ((Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%') and Pricebook2.IsActive=true)
	                                     						         and IsActive=true and Product2.RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and Product2.IsActive=true and Product2.Z_Costo_produzione__c>0 and
	                                     						         //BICSWT294 (Product2.Z_MDN__c includes (:trattativa.Z_Tipo_Negoziazione__c) or Product2.Z_Sottogruppo__r.Z_MDN__c includes (:trattativa.Z_Tipo_Negoziazione__c))
                                                           (Product2.Z_MDN__c includes (:trattativa.Tipo_Trattativa__c) or Product2.Z_Sottogruppo__r.Z_MDN__c includes (:trattativa.Tipo_Trattativa__c))
	                                     						         and Product2.Id IN :prodottiFind)
	                                     			Order by Name limit 900])
	                    {
	                        prodottiTrovati.addAll(currList);
	                    }

                }else
                {
                    SystemMessage.messageError('Informazione sul livello della trattativa e/o sul canale mancante. Specificare se la trattativa è su famiglie prodotto o su articoli.');
                }
            }else
            {
                SystemMessage.messageWarning('Il campo di ricerca deve contenere più di un carattere.');
            }

            return null;
        }catch(Exception e)
        {
            return SystemMessage.controllerError('selezioneProdotti2', e);
        }
    }

    public PageReference save()
    {
        try
        {
            if(prodottiTrovati!=null)
            {
                List<Z_Righe_MDN__c> newRighe = new List<Z_Righe_MDN__c>();

                for(Product2 curr: prodottiTrovati)
                {
                    if(curr.Z_Selezionato__c)
                    {
                        newRighe.add(RigheMDN_Manager.createRigaMDN(curr, trattativa));
                    }
                }

                if(newRighe.isEmpty())
                {
                    SystemMessage.messageWarning('Nessun prodotto è stato selezionato.');
                }else{

                	system.debug('$$$ newRighe '+newRighe);

                	//BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_10){
                  if(trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_10){

                		//BICSWT294 if(trattativa.AccountId!=null && trattativa.Z_GGRiferimento__c!=null)
                    if(trattativa.Cliente__c!=null && trattativa.GG_Punto_Vendita__c!=null)
		            		//BICSWT294 trattativa.Z_GGRiferimento__r = new Account(Z_IdCliente__c=trattativa.Z_GGRiferimento__r.Z_IDCliente__c,
                    //BICSWT294                                     Id=trattativa.Z_GGRiferimento__c);
                    trattativa.GG_Punto_Vendita__r = new Account(Z_IdCliente__c=trattativa.GG_Punto_Vendita__r.Z_IDCliente__c,
                                                    Id=trattativa.GG_Punto_Vendita__c);
		            	else
		            		//BICSWT294 if(trattativa.AccountId!=null && trattativa.Z_GGRiferimento__c==null)
                    if(trattativa.Cliente__c!=null && trattativa.GG_Punto_Vendita__c==null)
		            			//BICSWT294 trattativa.Z_GGRiferimento__r = new Account(Z_IdCliente__c=trattativa.Z_ID_Cliente__c,
                      //BICSWT294                                   Id=trattativa.AccountId);
                      trattativa.GG_Punto_Vendita__r = new Account(Z_IdCliente__c=trattativa.Cliente__r.Z_IDCliente__c,
                                                        Id=trattativa.Cliente__c);
                	}

                	//29/10/2012:Aborsani: invocazione ws sconti
                	VariabiliStatiche.runValorizzaCampiRigheMDN = true;
                	WS_ScontiManager.retrieveScontiMDN(newRighe, trattativa);
                	VariabiliStatiche.stopCalloutWsSconti = true;

                    Database.SaveResult[] result = Database.Insert(newRighe,false);
                    //PageReference page = new PageReference('/'+idTrattativa);
                    PageReference page = RigheMDN_Manager.getCurrectEditPage(trattativa);

                    for(Database.SaveResult sr:result)
                        if(!sr.isSuccess())
                        {
                            SystemMessage.messageError(sr.getErrors().get(0).getMessage());
                            page = null;
                        }


                    return page;
                }
            }else{

                SystemMessage.messageWarning('Nessun prodotto è stato selezionato.');
            }

        }catch(Exception e){

        	if(e instanceOf CalloutException)
            	SystemMessage.messageError(Cost.msgErrorWsSconti);
			else
            	return SystemMessage.controllerError('selezioneProdotti2', e);
        }

        return null;
    }

    public PageReference saveOther()
    {
        try
        {
            if(prodottiTrovati!=null)
            {
                List<Z_Righe_MDN__c> newRighe = new List<Z_Righe_MDN__c>();

                for(Product2 curr: prodottiTrovati)
                    if(curr.Z_Selezionato__c)
                        newRighe.add(RigheMDN_Manager.createRigaMDN(curr, trattativa));

                if(newRighe.isEmpty()){

                    SystemMessage.messageWarning('Nessun prodotto è stato selezionato.');
                }else{

                	system.debug('$$$ newRighe '+newRighe);

                	//BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_10){
                  if(trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_10){

                		//BICSWT294 if(trattativa.AccountId!=null && trattativa.Z_GGRiferimento__c!=null)
                    if(trattativa.Cliente__c !=null && trattativa.GG_Punto_Vendita__c!=null)
		            		//BICSWT294 trattativa.Z_GGRiferimento__r = new Account(Z_IdCliente__c=trattativa.Z_GGRiferimento__r.Z_IDCliente__c,
                    //BICSWT294                                 Id=trattativa.Z_GGRiferimento__c);
                    trattativa.GG_Punto_Vendita__r = new Account(Z_IdCliente__c=trattativa.GG_Punto_Vendita__r.Z_IDCliente__c,
                                                                                            Id=trattativa.GG_Punto_Vendita__c);

		            	else
		            		//BICSWT294 if(trattativa.AccountId!=null && trattativa.Z_GGRiferimento__c==null)
                    if(trattativa.Cliente__c!=null && trattativa.GG_Punto_Vendita__c==null)
		            			//BICSWT294trattativa.Z_GGRiferimento__r = new Account(Z_IdCliente__c=trattativa.Z_ID_Cliente__c,
                      //BICSWT294                                  Id=trattativa.AccountId);
                      trattativa.GG_Punto_Vendita__r = new Account(Z_IdCliente__c=trattativa.Cliente__r.Z_IDCliente__c,
                                                        Id=trattativa.Cliente__c);
}

                	//29/10/2012:Aborsani: invocazione ws sconti
                	VariabiliStatiche.runValorizzaCampiRigheMDN = true;
                	WS_ScontiManager.retrieveScontiMDN(newRighe, trattativa);

                	VariabiliStatiche.stopCalloutWsSconti = true;
                  Database.SaveResult[] result = Database.Insert(newRighe,false);

                    for(Database.SaveResult sr:result)
                        if(!sr.isSuccess()){

                            SystemMessage.messageError(sr.getErrors().get(0).getMessage());
                        }
                }
            }else{

                SystemMessage.messageWarning('Nessun prodotto è stato selezionato.');
            }


        }catch(Exception e){

        	if(e instanceOf CalloutException)
            	SystemMessage.messageError(Cost.msgErrorWsSconti);
        	else
            	return SystemMessage.controllerError('selezioneProdotti2', e);
        }

        return null;
    }

    public PageReference cancel()
    {
        PageReference page = new PageReference('/'+idTrattativa);
        page.setRedirect(true);

        return page;
    }
}