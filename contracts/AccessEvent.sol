// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/*
    Este contrato simula o registro de eventos de controle de acesso em condomínios,
    como "TAG validada", "face reconhecida" ou "portão aberto". Na prática real, 
    o hash seria gerado pelo sistema de segurança, mas aqui trabalhamos apenas com
    strings para simplificar a demonstração no Remix.

    O contrato implementa CRUD completo, além de transferência de titularidade do
    equipamento que registrou o evento. O objetivo didático é mostrar como seria
    armazenar esses eventos de forma imutável em uma blockchain permissionada.
*/

contract AccessEventRegistry {

    // Estrutura que representa um evento de acesso registrado
    struct AccessEvent {
        uint256 id;            // Identificador único do evento
        string hashEvento;     // Hash SHA-256 (simulado como string)
        string tipoAcesso;     // Ex.: "TAG", "FACE", "PORTAO"
        string equipamento;    // Qual equipamento gerou o registro
        uint256 timestamp;     // Horário do evento
        bool ativo;            // Soft delete: true = ativo, false = excluído
        address responsavel;   // Quem é o titular do equipamento
    }

    // Armazena todos os eventos por ID
    mapping(uint256 => AccessEvent) public eventos;

    // Controla a lista de IDs existentes, permitindo listagem
    uint256[] public listaIds;

    // Contador de IDs, facilitando auto-incremento
    uint256 private contador;

    /*
        CREATE
        Cria um novo evento, simulando a recepção de um hash gerado pelo sistema.
    */
    function criarEvento(
        string memory _hashEvento,
        string memory _tipoAcesso,
        string memory _equipamento,
        address _responsavel
    ) public returns (uint256) {

        contador++;

        AccessEvent memory novo = AccessEvent({
            id: contador,
            hashEvento: _hashEvento,
            tipoAcesso: _tipoAcesso,
            equipamento: _equipamento,
            timestamp: block.timestamp,
            ativo: true,
            responsavel: _responsavel
        });

        eventos[contador] = novo;
        listaIds.push(contador);

        return contador;
    }

    /*
        READ
        Retorna os dados completos de um evento pelo ID.
    */
    function lerEvento(uint256 _id)
        public
        view
        returns (
            uint256,
            string memory,
            string memory,
            string memory,
            uint256,
            bool,
            address
        )
    {
        AccessEvent memory e = eventos[_id];
        require(e.id != 0, "Evento inexistente");
        return (
            e.id,
            e.hashEvento,
            e.tipoAcesso,
            e.equipamento,
            e.timestamp,
            e.ativo,
            e.responsavel
        );
    }

    /*
        LISTAR TUDO
        Retorna todos os IDs, permitindo que o front (ou o aluno no remix)
        consulte quantos registros existem.
    */
    function listarIds() public view returns (uint256[] memory) {
        return listaIds;
    }

    /*
        UPDATE
        Atualiza informações descritivas do evento.
        Não alteramos o hash, pois na prática hashes reais não mudam.
    */
    function atualizarEvento(
        uint256 _id,
        string memory _tipoAcesso,
        string memory _equipamento
    ) public {
        require(eventos[_id].id != 0, "Evento inexistente");
        require(eventos[_id].ativo == true, "Evento inativo");

        eventos[_id].tipoAcesso = _tipoAcesso;
        eventos[_id].equipamento = _equipamento;
    }

    /*
        DELETE (soft delete)
        Não apagamos da blockchain, apenas marcamos como inativo.
    */
    function removerEvento(uint256 _id) public {
        require(eventos[_id].id != 0, "Evento inexistente");
        eventos[_id].ativo = false;
    }

    /*
        TRANSFERÊNCIA
        Transfere a responsabilidade do equipamento.
        Ex.: troca de porteiro, técnico, empresa, ou substituição do dispositivo.
    */
    function transferirResponsavel(uint256 _id, address _novoResponsavel) public {
        require(eventos[_id].id != 0, "Evento inexistente");
        eventos[_id].responsavel = _novoResponsavel;
    }
}