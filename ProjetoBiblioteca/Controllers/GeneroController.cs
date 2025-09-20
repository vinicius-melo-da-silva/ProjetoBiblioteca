using System.Data;
using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using ProjetoBiblioteca.Data;
using ProjetoBiblioteca.Models;

namespace ProjetoBiblioteca.Controllers
{
    public class GeneroController : Controller
    {
        private readonly Database db = new Database();

        [HttpGet]
        public IActionResult Index()
        {
            var lista = new List<Genero>();
            using var conn = db.GetConnection();
            using var cmd = new MySqlCommand("sp_genero_listar", conn);
            cmd.CommandType = CommandType.StoredProcedure;

            using var rd = cmd.ExecuteReader();
            while (rd.Read())
            {
                lista.Add(new Genero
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
        public IActionResult Criar(Genero model)
        {
            if (string.IsNullOrWhiteSpace(model.nome))
            {
                ModelState.AddModelError("", "Informe o nome do gênero.");
                return View(model);
            }

            using var conn = db.GetConnection();
            using var cmd = new MySqlCommand("sp_genero_criar", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("p_nome", model.nome);

            cmd.ExecuteNonQuery();

            TempData["ok"] = "Gênero cadastrado!";
            return RedirectToAction(nameof(Index));
        }

        [HttpGet]
        public IActionResult Editar(int id)
        {
            Genero? genero = null;

            using var conn = db.GetConnection();
            using var cmd = new MySqlCommand("sp_genero_obter", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("p_id", id);

            using var rd = cmd.ExecuteReader();
            if (rd.Read())
            {
                genero = new Genero
                {
                    id = rd.GetInt32("id"),
                    nome = rd.GetString("nome"),                    
                };
            }

            if (genero == null) return NotFound();

            return View(genero);
        }

        [HttpPost, ValidateAntiForgeryToken]
        public IActionResult Editar(Genero model)
        {
            if (model.id <= 0) return NotFound();
            if (string.IsNullOrWhiteSpace(model.nome))
            {
                ModelState.AddModelError("", "Informe o nome do gênero.");
                return View(model);
            }

            using var conn = db.GetConnection();
            using var cmd = new MySqlCommand("sp_genero_atualizar", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("p_id", model.id);
            cmd.Parameters.AddWithValue("p_nome", model.nome);

            cmd.ExecuteNonQuery();

            TempData["ok"] = "Gênero atualizado!";
            return RedirectToAction(nameof(Index));
        }

        [HttpPost, ValidateAntiForgeryToken]
        public IActionResult Excluir(int id)
        {
            try
            {
                using var conn = db.GetConnection();
                using var cmd = new MySqlCommand("sp_genero_excluir", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("p_id", id);
                cmd.ExecuteNonQuery();

                TempData["ok"] = "Gênero excluído!";
            }
            catch (MySqlException ex)
            {
                TempData["ok"] = "Erro: " + ex.Message;
            }

            return RedirectToAction(nameof(Index));
        }
    }
}
