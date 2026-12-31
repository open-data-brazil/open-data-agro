package catalog

import "strings"

// CONABSourcePortalURL is the mandatory portal URL for all CONAB catalog entries.
const CONABSourcePortalURL = "https://portaldeinformacoes.conab.gov.br/download-arquivos.html"

// ANPCombustiveisPortalURL is the ANP weekly fuel price survey listing page.
const ANPCombustiveisPortalURL = "https://www.gov.br/anp/pt-br/assuntos/precos-e-defesa-da-concorrencia/precos/levantamento-de-precos-de-combustiveis-ultimas-semanas-pesquisadas"

// SourcePortalURL returns the portal URL for a registry entry.
func SourcePortalURL(datasetID DatasetID) string {
	if strings.HasPrefix(datasetID.String(), "conab.") {
		return CONABSourcePortalURL
	}
	if strings.HasPrefix(datasetID.String(), "anp.") {
		return ANPCombustiveisPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "ibge.pam-") {
		return IBGESIDRAPAMURL
	}
	if strings.HasPrefix(datasetID.String(), "ibge.lspa-") {
		return IBGESIDRALSPAURL
	}
	if strings.HasPrefix(datasetID.String(), "ibge.pevs-") {
		return IBGESIDRAPEVSURL
	}
	if strings.HasPrefix(datasetID.String(), "ibge.ppm-") {
		return IBGESIDRAPAMURL
	}
	if strings.HasPrefix(datasetID.String(), "ibge.") {
		return IBGELocalidadesDocsURL
	}
	if strings.HasPrefix(datasetID.String(), "inmet.") {
		return INMETBDMEPPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "bcb.") {
		return BCBDadosAbertosURL
	}
	if strings.HasPrefix(datasetID.String(), "cepea.") {
		return CEPEAPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "mdic.") {
		return MDICComexStatPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "antt.") {
		return ANTTDadosAbertosPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "mapa.") {
		return MAPADadosAbertosPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "b3.") {
		return B3MarketDataPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "usda.") {
		if datasetID.String() == "usda.wasde" {
			return USDAWASDEPortalURL
		}
		if datasetID.String() == "usda.gats-trade" {
			return USDAFASGATSPortalURL
		}
		return USDAFASPSDPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "argentina.") {
		if datasetID.String() == "argentina.magyp-producion-granos" {
			return MAGyPDatosAbiertosURL
		}
		return BCRAPublicacionesURL
	}
	if strings.HasPrefix(datasetID.String(), "oecd-fao.") {
		return OECDFAOOutlookPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "fao.") {
		if datasetID.String() == "fao.food-price-index" {
			return FAOFFPIPortalURL
		}
		return FAOFaostatPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "worldbank.") {
		return WorldBankCommodityMarketsURL
	}
	if strings.HasPrefix(datasetID.String(), "noaa.") {
		return NOAANCEIPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "eia.") {
		return EIAOpenDataPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "igc.") {
		return IGCGOIPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "eurostat.") {
		return EurostatAgDatabaseURL
	}
	if strings.HasPrefix(datasetID.String(), "un.") {
		return UNComtradePortalURL
	}
	if strings.HasPrefix(datasetID.String(), "ana.") {
		return ANADadosAbertosPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "antaq.") {
		return ANTAQDadosAbertosPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "dnit.") {
		return DNITDadosAbertosPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "ipea.") {
		return IPEADataPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "aneel.") {
		return ANEEDadosAbertosPortalURL
	}
	if strings.HasPrefix(datasetID.String(), "bndes.") {
		return BNDESDadosAbertosPortalURL
	}
	return ""
}

// DNITDadosAbertosPortalURL is the DNIT open data portal URL.
const DNITDadosAbertosPortalURL = "https://servicos.dnit.gov.br/dadosabertos/"

// IPEADataPortalURL is the IPEA data portal URL.
const IPEADataPortalURL = "https://www.ipea.gov.br/portal/"

// ANADadosAbertosPortalURL is the ANA open data portal URL.
const ANADadosAbertosPortalURL = "https://www.gov.br/ana/pt-br/acesso-a-informacao/dados-abertos"

// ANTAQDadosAbertosPortalURL is the ANTAQ open data portal URL.
const ANTAQDadosAbertosPortalURL = "https://www.gov.br/antaq/pt-br/acesso-a-informacao/dados-abertos"

// NOAANCEIPortalURL is the NOAA NCEI climate monitoring portal URL.
const NOAANCEIPortalURL = "https://www.ncei.noaa.gov/access/monitoring/"

// EIAOpenDataPortalURL is the U.S. EIA Open Data portal URL.
const EIAOpenDataPortalURL = "https://www.eia.gov/opendata/"

// IGCGOIPortalURL is the IGC Grains and Oilseeds Index public page.
const IGCGOIPortalURL = "https://igc.int/en/public-site/markets/marketinfo-goi.aspx"

// EurostatAgDatabaseURL is the Eurostat agriculture database portal URL.
const EurostatAgDatabaseURL = "https://ec.europa.eu/eurostat/web/agriculture/database"

// BCRAPublicacionesURL is the BCRA principal variables portal URL.
const BCRAPublicacionesURL = "https://www.bcra.gob.ar/PublicacionesEstadisticas/Principales_variables.asp"

// UNComtradePortalURL is the UN Comtrade Plus portal URL.
const UNComtradePortalURL = "https://comtradeplus.un.org/"

// WorldBankCommodityMarketsURL is the World Bank commodity markets portal URL.
const WorldBankCommodityMarketsURL = "https://www.worldbank.org/en/research/commodity-markets"

// FAOFaostatPortalURL is the FAO FAOSTAT data portal URL.
const FAOFaostatPortalURL = "https://www.fao.org/faostat/en/#data"

// FAOFFPIPortalURL is the FAO Food Price Index portal URL.
const FAOFFPIPortalURL = "https://www.fao.org/worldfoodsituation/foodpricesindex/en/"

// OECDFAOOutlookPortalURL is the OECD-FAO Agricultural Outlook dataset page.
const OECDFAOOutlookPortalURL = "https://www.oecd.org/en/data/datasets/oecd-fao-agricultural-outlook.html"

// MAGyPDatosAbiertosURL is the Argentina MAGyP open data portal URL.
const MAGyPDatosAbiertosURL = "https://datos.magyp.gob.ar/"

// USDAFASPSDPortalURL is the USDA FAS PSD Online portal URL.
const USDAFASPSDPortalURL = "https://apps.fas.usda.gov/psdonline/"

// USDAFASGATSPortalURL is the USDA FAS GATS portal URL.
const USDAFASGATSPortalURL = "https://apps.fas.usda.gov/gats/"

// USDAWASDEPortalURL is the USDA WASDE report portal URL.
const USDAWASDEPortalURL = "https://www.usda.gov/oce/commodity-markets/wasde"

// B3MarketDataPortalURL is the B3 market data portal URL.
const B3MarketDataPortalURL = "https://www.b3.com.br/pt_br/market-data-e-indices/servicos-de-dados/market-data/historico/boletins-diarios/pesquisa-por-pregao/"

// MAPADadosAbertosPortalURL is the MAPA open data portal URL.
const MAPADadosAbertosPortalURL = "https://dados.agricultura.gov.br/"

// ANTTDadosAbertosPortalURL is the ANTT open data portal URL.
const ANTTDadosAbertosPortalURL = "https://dados.antt.gov.br/"

// MDICComexStatPortalURL is the MDIC Comex Stat portal and API documentation URL.
const MDICComexStatPortalURL = "https://comexstat.mdic.gov.br/"

// CEPEAPortalURL is the CEPEA/ESALQ-USP indicators portal URL.
const CEPEAPortalURL = "https://www.cepea.org.br/"

// BCBDadosAbertosURL is the BCB open data portal URL.
const BCBDadosAbertosURL = "https://dadosabertos.bcb.gov.br/"

// IBGELocalidadesDocsURL is the IBGE Localidades API documentation URL.
const IBGELocalidadesDocsURL = "https://servicodados.ibge.gov.br/api/docs/localidades"

// IBGESIDRAPAMURL is the IBGE SIDRA PAM survey portal URL.
const IBGESIDRAPAMURL = "https://sidra.ibge.gov.br/pesquisa/pam"

// IBGESIDRALSPAURL is the IBGE SIDRA LSPA survey portal URL.
const IBGESIDRALSPAURL = "https://sidra.ibge.gov.br/pesquisa/lspa"

// IBGESIDRAPEVSURL is the IBGE SIDRA PEVS survey portal URL.
const IBGESIDRAPEVSURL = "https://sidra.ibge.gov.br/pesquisa/pevs"

// ANEEDadosAbertosPortalURL is the ANEEL open data portal URL.
const ANEEDadosAbertosPortalURL = "https://dadosabertos.aneel.gov.br/"

// BNDESDadosAbertosPortalURL is the BNDES open data portal URL.
const BNDESDadosAbertosPortalURL = "https://dadosabertos.bndes.gov.br/"

// INMETBDMEPPortalURL is the INMET BDMEP historical data portal URL.
const INMETBDMEPPortalURL = "https://bdmep.inmet.gov.br/"
