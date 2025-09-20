using System.Data;
using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using ProjetoBiblioteca.Data;
using ProjetoBiblioteca.Models;

namespace ProjetoBiblioteca.Controllers
{
    namespace ProjetoBiblioteca.Controllers
    {
        public class EditoraController : Controller
        {
            private readonly Database db = new Database();
                    
            [HttpGet]
            public IActionResult Index()
            {
                var lista = new List<Editora>();
                using var conn = db.GetConnection();
                using var cmd = new MySqlCommand("sp_editora_listar", conn);
                cmd.CommandType = CommandType.StoredProcedure;

                using var rd = cmd.ExecuteReader();
                while (rd.Read())
                {
                    lista.Add(new Editora
                    {
                        id = rd.GetInt32("id"),
                        nome = rd.GetString("nome"),                        
                    });
                }

                return View(lista);
            }

            [HttpGet]
            public IActionResult Criar()
            {
                return View();
            }

            [HttpPost, ValidateAntiForgeryToken]
            public IActionResult Criar(Editora vm)
            {
                if (string.IsNullOrWhiteSpace(vm.nome))
                {
                    ModelState.AddModelError("", "Informe o nome da editora.");
                    return View(vm);
                }

                using var conn = db.GetConnection();
                using var cmd = new MySqlCommand("sp_editora_criar", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("p_nome", vm.nome);

                cmd.ExecuteNonQuery();

                TempData["ok"] = "Editora cadastrada!";
                return RedirectToAction(nameof(Index));
            }

            [HttpGet]
            public IActionResult Editar(int id)
            {
                Editora? editora = null;
                using var conn = db.GetConnection();
                using var cmd = new MySqlCommand("sp_editora_obter", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("p_id", id);

                using var rd = cmd.ExecuteReader();
                if (rd.Read())
                {
                    editora = new Editora
                    {
                        id = rd.GetInt32("id"),
                        nome = rd.GetString("nome"),
                        criado_em = rd.GetDateTime("criado_em")
                    };
                }

                if (editora == null) return NotFound();

                return View(editora);
            }

            [HttpPost, ValidateAntiForgeryToken]
            public IActionResult Editar(Editora model)
            {
                if (model.id <= 0 || string.IsNullOrWhiteSpace(model.nome))
                {
                    ModelState.AddModelError("", "Dados inválidos.");
                    return View(model);
                }

                using var conn = db.GetConnection();
                using var cmd = new MySqlCommand("sp_editora_atualizar", conn);
                cmd.CommandType = CommandType.StoredProcedure;

                cmd.Parameters.AddWithValue("p_id", model.id);
                cmd.Parameters.AddWithValue("p_nome", model.nome);

                cmd.ExecuteNonQuery();

                TempData["ok"] = "Editora atualizada!";
                return RedirectToAction(nameof(Index));
            }

            public IActionResult Excluir(int id)
            {
                try
                {
                    using var conn = db.GetConnection();
                    using var cmd = new MySqlCommand("sp_editora_excluir", conn);
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("p_id", id);

                    cmd.ExecuteNonQuery();

                    TempData["ok"] = "Editora excluída!";
                }
                catch (MySqlException ex)
                {
                    TempData["erro"] = ex.Message;
                }

                return RedirectToAction(nameof(Index));
            }
        }
    }
}
