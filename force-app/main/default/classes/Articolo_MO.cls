/**
* Emanuele Martini
* Data: 22 Aprile 2009
* Modifica: 03/04/2019 MRigamonti modifiche Lookup Trattativa__c
**/
public class Articolo_MO 
{
	public Id           idRiga{get; set;}
	public Id           idTrattativa{get;set;}
	public Id           idProdotto{get;set;}
	
	public Boolean      inOmaggio{get;set;}
	public String       prodotto{get;set;}
	public Integer      quantita{get;set;}
	public Double       prezzoRR{get;set;}
	public Double       scontoMO{get;set;}
	public Double       scontoBase{get;set;}
	public Double		fascia {get; set;}
	public Decimal      importoMO{get;set;}
	public Decimal      importoMO_CF{get;set;}
	public Boolean      articSoloOmaggio{get; set;}
	
	public Double       scontoGG{get;set;}
	public Double       riordinoGG{get;set;}
	
	private String      mdn{get;set;}
	
	public Articolo_MO(Z_Righe_MDN__c riga, String mdn) 
	{	
		this.mdn = mdn;
		
		this.idRiga = riga.Id;
		this.idTrattativa = riga.Trattativa__c;
		this.idProdotto = riga.Z_Prodotto__c;
		this.inOmaggio = false;
		this.prodotto = riga.Z_Prodotto__r.ProductCode;
		this.quantita = 0;
		this.prezzoRR = riga.Z_Prezzo_RR__c==null?0:riga.Z_Prezzo_RR__c;
		this.articSoloOmaggio = false;
		
		if(mdn.equals(Cost.NEGOZIAZIONE_08) || mdn.equals(Cost.NEGOZIAZIONE_01))
		{
			//this.scontoMO = riga.Z_Macrofamiglia__r.Z_Sconto_MO__c==null?0:riga.Z_Macrofamiglia__r.Z_Sconto_MO__c;
			this.scontoBase = riga.Z_Sconto_Base__c==null?0:riga.Z_Sconto_Base__c;
		}
		//BICSWITCHON 24/07/2020
		/*else if(mdn.equals(Cost.NEGOZIAZIONE_07) || mdn.equals(Cost.NEGOZIAZIONE_06))
		{
			this.scontoBase = riga.Z_Sconto_Base__c==null?0:riga.Z_Sconto_Base__c;
			this.scontoGG = riga.Z_Sconto_GG__c==null?0:riga.Z_Sconto_GG__c;
			//this.riordinoGG = riga.Z_RiordinoGG__c==null?0:riga.Z_RiordinoGG__c;
			this.fascia = riga.Z_Scost_Listini__c==null?0:riga.Z_Scost_Listini__c;
		}*/
		
		this.importoMO = 0;
		this.importoMO_CF = 0;
	}
	
	public Articolo_MO(Z_Articoli_MO__c artPrev, String mdn)
	{
		System.debug('articolo ' + artPrev);
		this.mdn = mdn;
		
		this.idRiga = artPrev.Z_Righe_MDN__c;
		this.idTrattativa = artPrev.Trattativa__c;
		this.idProdotto = artPrev.Z_Prodotto__c;
		this.inOmaggio = false;
		this.prodotto = artPrev.Name;
		this.quantita = Math.round(artPrev.Z_Quantita__c==null?0:artPrev.Z_Quantita__c);
		this.prezzoRR = artPrev.Z_Prezzo_listino_RR__c==null?0:artPrev.Z_Prezzo_listino_RR__c;
		this.articSoloOmaggio = artPrev.Z_Articolo_solo_omaggio__c;
		
		if(mdn.equals(Cost.NEGOZIAZIONE_08) || mdn.equals(Cost.NEGOZIAZIONE_01))
		{
			//this.scontoMO = artPrev.Z_ScontoMO__c==null?0:artPrev.Z_ScontoMO__c;
			this.scontoBase = artPrev.Z_Sconto_base__c==null?0:artPrev.Z_Sconto_base__c;
		}
		//BICSWITCHON 24/07/2020
		/*else if(mdn.equals(Cost.NEGOZIAZIONE_07) || mdn.equals(Cost.NEGOZIAZIONE_06))
		{
			this.scontoBase = artPrev.Z_Sconto_base__c==null?0:artPrev.Z_Sconto_base__c;
			this.scontoGG = artPrev.Z_Sconto_GG__c==null?0:artPrev.Z_Sconto_GG__c;
			//this.riordinoGG = artPrev.Z_Extra_RiordinoGG__c==null?0:artPrev.Z_Extra_RiordinoGG__c;
			this.fascia = artPrev.Z_Scost_Listini__c==null?0:artPrev.Z_Scost_Listini__c;
		}*/
		
		this.importoMO = 0;
		this.importoMO_CF = 0;
		
		this.importoMO = this.importoMO.setScale(Z_Righe_MDN__c.Z_MOImpegnato__c.getDescribe().getScale());
		this.importoMO_CF = this.importoMO_CF.setScale(Z_Righe_MDN__c.Z_MOImpegnato__c.getDescribe().getScale());
	}
	
	public Double calcImportoMO()
	{
		importoMO = 0;
				
		if(inOmaggio)
		{
			if(mdn.equals(Cost.NEGOZIAZIONE_08) || mdn.equals(Cost.NEGOZIAZIONE_01)){
				importoMO = (prezzoRR*quantita*(1-(scontoBase/100)));
			}
			//BICSWITCHON 24/07/2020
			/*else if(mdn.equals(Cost.NEGOZIAZIONE_07) || mdn.equals(Cost.NEGOZIAZIONE_06))
			{
				importoMO_CF = (prezzoRR*quantita*(1-(scontoBase/100)));
				importoMO = prezzoRR*quantita*(1-(fascia/100))*(1-(scontoGG/100));
			}*/
		}
		
		this.importoMO = this.importoMO.setScale(Z_Righe_MDN__c.Z_MOImpegnato__c.getDescribe().getScale());
		this.importoMO_CF = this.importoMO_CF.setScale(Z_Righe_MDN__c.Z_MOImpegnato__c.getDescribe().getScale());			
		return importoMO;
	}
	
	public Z_Articoli_MO__c generaArticoloMO(Id idCodiceMaster)
	{
		Z_Articoli_MO__c art = new Z_Articoli_MO__c();
		
		art.Z_Righe_MDN__c = idRiga;
		art.Trattativa__c = idTrattativa;
		art.Name = prodotto;
		art.Z_Prodotto__c = idProdotto;
		art.Z_Quantita_Omaggio__c = quantita;
		art.Z_Prezzo_listino_RR__c = prezzoRR;
		//art.Z_ScontoMO__c = scontoMO;
		art.Z_MO_per_CF__c = importoMO_CF;
		art.Z_MO_impegnato__c = importoMO;
		art.Z_Codice_Master__c = idCodiceMaster;
		if(art.Z_Articolo_solo_omaggio__c)
		{
			art.Z_Sconto_Base_Appoggio__c = scontoBase;
			art.Z_ScontoGG_App__c = scontoGG;
			art.Z_Scost_Listini__c = fascia;
		}
		return art;
	}
}