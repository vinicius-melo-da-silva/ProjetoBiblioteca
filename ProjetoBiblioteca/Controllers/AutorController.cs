using System.Data;
using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using ProjetoBiblioteca.Data;
using ProjetoBiblioteca.Models;

namespace ProjetoBiblioteca.Controllers 
{ public class AutorController : Controller 
    { 
        private readonly Database db = new Database(); 
        
        [HttpGet] public IActionResult Index() 
        { 
            var lista = new List<Autor>(); 

            using var conn = db.GetConnection(); 

            using var cmd = new MySqlCommand("sp_autor_listar", conn) 

            { CommandType = CommandType.StoredProcedure }; 

            using var rd = cmd.ExecuteReader(); 

            while (rd.Read()) 
            {
                lista.Add(
                    new Autor { 
                        id = rd.GetInt32("id"), 
                        nome = rd.GetString("nome"), 
                    }); } 
            return View(lista); } 
        
        [HttpGet] public IActionResult Criar() 
        { 
            return View(); 
        } 
        
        [HttpPost, ValidateAntiForgeryToken] 
        public IActionResult Criar(Autor vm) 
        { 
            if (
                string.IsNullOrWhiteSpace(vm.nome)
                ) 
            { ModelState.AddModelError("", "Informe o nome do autor."); 

                return View(vm); } using var conn = db.GetConnection(); 

            using var cmd = new MySqlCommand("sp_autor_criar", conn) 

            { CommandType = CommandType.StoredProcedure }; 

            cmd.Parameters.AddWithValue("p_nome", vm.nome); 

            cmd.ExecuteNonQuery(); TempData["ok"] = "Autor cadastrado!"; 

            return RedirectToAction(nameof(Index)); 
        } 

       [HttpGet] 
        public IActionResult Editar(int id) 

        { 
            Autor? autor = null; 

            using var conn = db.GetConnection(); 

            using var cmd = new MySqlCommand("sp_autor_obter", conn) 

            { CommandType = CommandType.StoredProcedure }; 

            cmd.Parameters.AddWithValue("p_id", id); 

            using var rd = cmd.ExecuteReader(); 

            if (rd.Read()) 
            { 
                autor = new Autor 
                { 
                    id = rd.GetInt32("id"), 
                    nome = rd.GetString("nome") 
                }; 
            } 
            if (autor == null) 

            return NotFound(); 

            return View(autor); 

            }
        
        [HttpPost, ValidateAntiForgeryToken] 
        public IActionResult Editar(Autor vm) 
        { 
            if (vm.id <= 0) return NotFound(); 

            if (string.IsNullOrWhiteSpace(vm.nome)) 

            { ModelState.AddModelError("", "Informe o nome do autor."); 

                return View(vm); } using var conn = db.GetConnection(); 

            using var cmd = new MySqlCommand("sp_autor_atualizar", conn) 

            { CommandType = CommandType.StoredProcedure }; 

            cmd.Parameters.AddWithValue("p_id", vm.id); 

            cmd.Parameters.AddWithValue("p_nome", vm.nome); 

            cmd.ExecuteNonQuery(); TempData["ok"] = "Autor atualizado!"; 

            return RedirectToAction(nameof(Index)); } 
        
        [HttpPost, ValidateAntiForgeryToken] 
        public IActionResult Excluir(int id) 

        { using var conn = db.GetConnection();

            using var cmd = new MySqlCommand("sp_autor_excluir", conn)
            
            { CommandType = CommandType.StoredProcedure }; 

            cmd.Parameters.AddWithValue("p_id", id); cmd.ExecuteNonQuery(); 

            TempData["ok"] = "Autor excluído!"; 

            return RedirectToAction(nameof(Index)); 
        } 
    } 
}